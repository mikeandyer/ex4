# DeploymentStrategy: dev-server

**策略名稱**：`dev-server`（預設）
**軸**：DeploymentStrategy（軸二）
**使用場景**：本機開發 — 在本機啟動 `next dev` 子程序

---

## TOML 設定

```toml
[deployment.dev-server]
port                  = 0                   # 0 = 自動分配可用 port（環境變數：SERVER_PORT）
health_check_timeout  = 30000               # 等待伺服器啟動的逾時（毫秒）
health_check_interval = 500                 # 輪詢間隔（毫秒）
```

## 環境變數覆蓋

| 環境變數 | 說明 |
|---------|------|
| `SERVER_PORT` | 覆蓋 port（`0` = 自動分配） |
| `HEALTH_CHECK_TIMEOUT` | 覆蓋逾時（毫秒） |

## Port 分配策略

預設使用 **動態 port 分配**（port `0`），避免多個測試程序同時執行時的 port 衝突。
流程：先用 `net.createServer().listen(0)` 取得 OS 分配的可用 port，關閉後立即傳給 `next dev --port`。

若需固定 port（如 debug 用途），可透過環境變數指定：`SERVER_PORT=3000`。

## 前置條件

- Next.js 專案已安裝（`npm install`）
- `npx next dev` 可正常啟動

## 參考實作

**檔案路徑**：`specs/features/support/deployment/dev-server-strategy.ts`

```typescript
import { DeploymentStrategy } from './deployment-strategy';
import { spawn, ChildProcess } from 'child_process';
import { createServer } from 'net';
import type { AddressInfo } from 'net';
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [deployment.dev-server] 子表） */
interface DevServerOptions {
  port?: number;
  health_check_timeout?: number;
  health_check_interval?: number;
}

export class DevServerStrategy implements DeploymentStrategy {
  private childProcess?: ChildProcess;
  private baseUrl: string = '';

  private get options(): DevServerOptions {
    return config.deployment.options as DevServerOptions;
  }

  async prepare(): Promise<void> {
    const configuredPort = Number(process.env.SERVER_PORT ?? this.options.port ?? 0);
    const port = configuredPort === 0 ? await this.findFreePort() : configuredPort;

    this.childProcess = spawn('npx', ['next', 'dev', '--port', String(port)], {
      cwd: config.paths.nextjsRoot,
      env: { ...process.env },
      stdio: 'pipe',
    });

    this.baseUrl = `http://localhost:${port}`;
    await this.waitForReady();
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  async cleanup(): Promise<void> {
    if (this.childProcess) {
      this.childProcess.kill();
      this.childProcess = undefined;
    }
  }

  /** 讓 OS 分配一個可用的 port，避免多程序衝突 */
  private findFreePort(): Promise<number> {
    return new Promise((resolve, reject) => {
      const server = createServer();
      server.listen(0, () => {
        const port = (server.address() as AddressInfo).port;
        server.close((err) => (err ? reject(err) : resolve(port)));
      });
      server.on('error', reject);
    });
  }

  private async waitForReady(): Promise<void> {
    const timeout = Number(
      process.env.HEALTH_CHECK_TIMEOUT
      ?? this.options.health_check_timeout
      ?? 30_000,
    );
    const interval = Number(this.options.health_check_interval ?? 500);
    const deadline = Date.now() + timeout;

    while (Date.now() < deadline) {
      try {
        await fetch(this.baseUrl);
        return;
      } catch {
        await new Promise((r) => setTimeout(r, interval));
      }
    }

    throw new Error(
      `Next.js dev server 未在 ${timeout}ms 內啟動（${this.baseUrl}）`,
    );
  }
}
```

## Registry 註冊

```typescript
// resolve-deployment-strategy.ts
'dev-server': () => new DevServerStrategy(),
```

## 使用方式

```bash
# 預設（自動分配 port，不需指定）
npx cucumber-js

# 固定 port（debug 用途）
SERVER_PORT=3000 npx cucumber-js

# 多程序平行執行（各自取得不同的 port，互不衝突）
npx cucumber-js --tags @billing &
npx cucumber-js --tags @domains &
```
