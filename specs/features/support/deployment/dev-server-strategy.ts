/**
 * DevServerStrategy — 在本機啟動 next dev 的具體策略。
 *
 * 生命週期：
 *   prepare()    → 取得可用 port → 啟動 next dev（子程序）→ 等待伺服器 ready
 *   getBaseUrl()  → 回傳 http://localhost:{port}
 *   cleanup()    → 終止子程序
 *
 * Port 分配策略：
 *   預設使用動態 port 分配（port = 0），避免多程序同時執行時的衝突。
 *   若需固定 port（如 debug 用途），設定 SERVER_PORT=3000。
 */

// 匯入部署策略介面，此類別必須實作該介面定義的所有方法
import { DeploymentStrategy } from './deployment-strategy';
// 匯入 Node.js 子程序模組：spawn 用於啟動子程序，ChildProcess 是子程序的型別
import { spawn, ChildProcess } from 'child_process';
// 匯入 Node.js 網路模組的 createServer，用於建立臨時伺服器以找到可用的 port
import { createServer } from 'net';
// 匯入 AddressInfo 型別，用於從伺服器取得綁定的位址資訊（包含 port）
import type { AddressInfo } from 'net';
// 匯入 rmSync（同步刪除檔案/目錄），用於清除殘留的快取與 lock 檔案
import { rmSync, createWriteStream } from 'fs';
// 匯入 join（路徑組合），用於安全地組合檔案路徑
import { join } from 'path';
// 匯入專案的測試組態（從 test-config.toml 讀取的設定值）
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [deployment.dev-server] 子表） */
interface DevServerOptions {
  port?: number;                    // 指定 dev server 使用的 port（0 表示自動分配）
  health_check_timeout?: number;    // 健康檢查的最大等待時間（毫秒）
  health_check_interval?: number;   // 健康檢查的輪詢間隔（毫秒）
  warmup_urls?: string[];           // 需要預先暖機的 API 路由路徑陣列
}

// 匯出 DevServerStrategy 類別，實作 DeploymentStrategy 介面
export class DevServerStrategy implements DeploymentStrategy {
  // 儲存 next dev 子程序的參照，用於後續清理時終止它
  private childProcess?: ChildProcess;
  // 儲存 dev server 的基礎 URL（例如 http://localhost:3000）
  private baseUrl: string = '';

  // getter：從全域組態中取得本策略的選項（型別轉換為 DevServerOptions）
  private get options(): DevServerOptions {
    return config.deployment.options as DevServerOptions;
  }

  // prepare()：啟動 dev server 的完整流程（取得 port → 清快取 → 啟動程序 → 等待就緒 → 暖機）
  async prepare(): Promise<void> {
    // 決定要使用的 port：優先讀環境變數 SERVER_PORT，其次讀 TOML 設定，最後預設為 0（自動分配）
    const configuredPort = Number(process.env.SERVER_PORT ?? this.options.port ?? 0);
    // 若 port 為 0，則呼叫 findFreePort() 讓作業系統分配一個可用的 port；否則使用指定的 port
    const port = configuredPort === 0 ? await this.findFreePort() : configuredPort;

    // ── 步驟 0：清除殘留的 dev lock 及 Turbopack cache（前次異常終止可能導致損毀）──
    // 組合出 .next/dev 目錄的完整路徑
    const nextDevDir = join(config.paths.nextjsRoot, '.next', 'dev');
    try {
      // 清除 Turbopack 內部資料庫（cache/ 子目錄）
      rmSync(join(nextDevDir, 'cache'), { recursive: true, force: true });
    } catch {
      // 刪除失敗時忽略錯誤（目錄可能不存在）
    }
    try {
      // 清除已編譯的路由產物（server/ 子目錄）
      // webpack vendor chunk 名稱含 content-hash，跨 session 重用舊產物時
      // 新版 route.js 可能引用已不存在的 vendor chunk，導致 Cannot find module 錯誤。
      // 每次啟動時清除，確保從頭重新編譯，避免 stale vendor chunk 污染。
      rmSync(join(nextDevDir, 'server'), { recursive: true, force: true });
    } catch {
      // 刪除失敗時忽略錯誤（目錄可能不存在）
    }
    try {
      // 清除殘留的 lock 檔案，避免新啟動的 dev server 被舊 lock 擋住
      rmSync(join(nextDevDir, 'lock'), { force: true });
    } catch {
      // 刪除失敗時忽略錯誤（檔案可能不存在）
    }

    // ── 步驟 1：啟動 next dev 子程序 ──
    // 使用 spawn 啟動 npx next dev，加上 --webpack 旗標避免 Turbopack 在多程序並行時的快取損毀問題
    // detached: true 建立獨立的程序群組（process group），確保 cleanup() 能透過 process.kill(-pid) 終止整個樹
    // （next-server 是子程序的孫子程序，若不用 process group kill 會殘留，導致下次測試的 .next/dev/ 競態問題）
    this.childProcess = spawn('npx', ['next', 'dev', '--webpack', '--port', String(port)], {
      cwd: config.paths.nextjsRoot,   // 設定工作目錄為 Next.js 專案根目錄
      env: { ...process.env },         // 繼承當前程序的所有環境變數
      stdio: 'pipe',                   // 將子程序的 stdin/stdout/stderr 以 pipe 方式連接
      detached: true,                  // 建立新的程序群組，使 process.kill(-pid) 能終止整個子樹
    });

    // 設定 baseUrl 為 localhost 加上分配到的 port
    this.baseUrl = `http://localhost:${port}`;

    // 將 dev server 的 stdout/stderr 寫入 log 檔案，便於測試後診斷問題
    const logStream = createWriteStream('/tmp/next-dev-server.log', { flags: 'w' });
    this.childProcess.stdout?.pipe(logStream);
    this.childProcess.stderr?.pipe(logStream);

    // ── 步驟 2：等待伺服器 ready ──
    // 透過輪詢 health check 確認 dev server 已經可以接受請求
    await this.waitForReady();

    // ── 步驟 3：暖機請求以觸發 Turbopack 惰性編譯 API 路由 ──
    // 對指定的 URL 發送請求，讓 Next.js 預先編譯這些路由
    await this.warmupRoutes();
  }

  // getBaseUrl()：回傳 dev server 的基礎 URL（例如 http://localhost:3456）
  getBaseUrl(): string {
    return this.baseUrl;
  }

  // cleanup()：清理資源，終止 dev server 子程序並刪除殘留的 lock 檔案
  async cleanup(): Promise<void> {
    // 檢查子程序是否存在
    if (this.childProcess) {
      // 將子程序參照暫存到區域變數，然後清除類別屬性（避免重複清理）
      const proc = this.childProcess;
      this.childProcess = undefined;

      // 以 process group kill 終止整個子樹（npx → node next dev → next-server）
      // 因為 spawn 使用 detached: true，proc.pid 是新程序群組的 group leader
      // process.kill(-pid) 對整個群組發送訊號，確保 next-server 孫子程序也被終止
      const pgid = proc.pid;
      try {
        if (pgid) process.kill(-pgid, 'SIGTERM');
      } catch {
        // 程序可能已結束，忽略錯誤
      }
      // 等待子程序退出，若 5 秒內未退出則強制以 SIGKILL 終止整個群組
      await new Promise<void>((resolve) => {
        // 設定 5 秒的超時計時器
        const timeout = setTimeout(() => {
          try {
            if (pgid) process.kill(-pgid, 'SIGKILL');  // 超時後強制終止整個群組
          } catch { /* 程序可能已結束 */ }
          resolve();             // 解除 Promise 等待
        }, 5_000);
        // 監聽子程序的 exit 事件
        proc.on('exit', () => {
          clearTimeout(timeout); // 子程序已退出，取消超時計時器
          resolve();             // 解除 Promise 等待
        });
      });

      // 清除殘留的 lock 檔案，確保下次啟動不會被擋住
      try {
        rmSync(join(config.paths.nextjsRoot, '.next', 'dev', 'lock'), { force: true });
      } catch {
        // 刪除失敗時忽略錯誤
      }
    }
  }

  /** 讓 OS 分配一個可用的 port，避免多程序衝突 */
  private findFreePort(): Promise<number> {
    return new Promise((resolve, reject) => {
      // 建立一個臨時的 TCP 伺服器
      const server = createServer();
      // 監聽 port 0，作業系統會自動分配一個可用的 port
      server.listen(0, () => {
        // 從伺服器的位址資訊中取得被分配的 port 號
        const port = (server.address() as AddressInfo).port;
        // 立即關閉臨時伺服器，釋放該 port 給 next dev 使用
        server.close((err) => (err ? reject(err) : resolve(port)));
      });
      // 若伺服器建立或監聽時發生錯誤，拒絕 Promise
      server.on('error', reject);
    });
  }

  /**
   * 輪詢 health check，等待 Next.js 伺服器啟動完成。
   */
  private async waitForReady(): Promise<void> {
    // 讀取超時時間：優先環境變數 → TOML 設定 → 預設 30 秒
    const timeout = Number(
      process.env.HEALTH_CHECK_TIMEOUT
      ?? this.options.health_check_timeout
      ?? 30_000,
    );
    // 讀取輪詢間隔：從 TOML 設定讀取，預設 500 毫秒
    const interval = Number(this.options.health_check_interval ?? 500);
    // 計算截止時間（目前時間 + 超時時間）
    const deadline = Date.now() + timeout;

    // 在截止時間之前持續輪詢
    while (Date.now() < deadline) {
      try {
        // 對 baseUrl 發送 HTTP 請求（GET），測試伺服器是否已啟動
        await fetch(this.baseUrl);
        return; // 請求成功，伺服器已 ready，結束等待
      } catch {
        // 請求失敗（伺服器尚未啟動），等待一段間隔後重試
        await new Promise((r) => setTimeout(r, interval));
      }
    }

    // 超過截止時間仍未啟動成功，拋出錯誤
    throw new Error(
      `Next.js dev server 未在 ${timeout}ms 內啟動（${this.baseUrl}）`,
    );
  }

  /**
   * 對 API 路由發送暖機請求，觸發 Turbopack 惰性編譯。
   * 等待每個路由編譯完成後再繼續，確保測試開始前所有路由已就緒。
   *
   * 設定方式（test-config.toml [deployment.dev-server] 節）：
   *   warmup_urls = ["/api/edit-site/export"]
   */
  private async warmupRoutes(): Promise<void> {
    // 從 TOML 設定中讀取需要暖機的 URL 路徑陣列，預設為空陣列
    const warmupUrls: string[] = this.options.warmup_urls ?? [];
    // 若沒有設定任何暖機 URL，直接跳過
    if (warmupUrls.length === 0) return;

    // 暖機的最大等待時間：60 秒（每個路由）
    const warmupTimeout = 60_000;
    // 暖機輪詢的間隔：500 毫秒
    const warmupInterval = 500;

    // 逐一對每個暖機 URL 發送請求（sequential，避免並行請求導致 webpack vendor chunk 競態條件）
    for (const path of warmupUrls) {
      // 組合完整的暖機 URL（baseUrl + 路由路徑）
      const url = `${this.baseUrl}${path}`;
      // 計算此路由的暖機截止時間
      const deadline = Date.now() + warmupTimeout;

      // 持續輪詢直到路由回應非 Next.js HTML 404（表示已編譯完成）
      while (Date.now() < deadline) {
        try {
          // 對路由發送 GET 請求（不帶 auth token，觸發 401/405/200 等非錯誤回應）
          const res = await fetch(url);
          const contentType = res.headers.get('content-type') ?? '';
          // 若不是 HTML 404（Next.js 路由未找到），表示路由已編譯完成
          // 允許：200/401/403/405（正常業務回應）
          // 允許：JSON 404（路由存在，但資源 ID 不存在）
          // 允許：500（路由存在，但執行時出錯 - 等待重試）
          // 繼續重試：HTML 404（路由尚未編譯）、HTML 500（編譯失敗/競態）
          const isHtml = contentType.includes('text/html');
          const isHtmlError = isHtml && (res.status === 404 || res.status === 500);
          if (!isHtmlError) {
            break; // 路由已就緒，跳出輪詢迴圈
          }
          // HTML 404/500 表示路由尚未被編譯或有競態問題，繼續等待
        } catch {
          // 連線失敗（伺服器可能還在處理），繼續等待
        }
        // 等待一段間隔後再次輪詢
        await new Promise((r) => setTimeout(r, warmupInterval));
      }
    }
  }
}
