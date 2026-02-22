import { World, setWorldConstructor } from '@cucumber/cucumber';
import { PrismaClient } from '@generated/prisma';
import type { Browser, BrowserContext, Page } from 'playwright';

/**
 * JWT 輔助工具介面，用於產生測試用 token。
 * TODO: 在 hooks.ts 中實作
 */
export interface JwtHelper {
  generateToken(userId: string, role: string): string;
}

/**
 * CustomWorld — 所有 Step Definition 共享的狀態物件。
 *
 * Cucumber-js 在每個 Scenario 開始時自動建立一個新的 CustomWorld 實例，
 * 並在該 Scenario 的所有 Given / When / Then 步驟中以 `this` 傳入。
 *
 * === API-Actor / System-Actor 專用 ===
 * - lastResponse: 最後一次 Command 或 Query 的 HTTP 回應
 * - queryResult: 從 lastResponse 解析出的 JSON 內容
 * - prisma: Prisma Client，供 Aggregate-Given / Aggregate-Then 直接操作資料庫
 *
 * === Frontend-Actor 專用（Playwright） ===
 * - browser: Playwright 瀏覽器實例（BeforeAll 建立，AfterAll 關閉）
 * - browserContext: 瀏覽器上下文（Before 建立，After 關閉）
 * - page: Playwright 頁面（Before 建立，After 關閉）
 * - targetPath: 延遲導航目標（Given 設定，When/Then 觸發）
 *
 * === 共用 ===
 * - ids: 名稱對應 ID 的映射（例如 "Alice" → user UUID）
 * - memo: 複雜場景中的臨時狀態暫存
 * - baseUrl: Next.js 伺服器 URL
 * - jwtHelper: JWT token 產生器，供需要認證的 HTTP 請求使用
 */
export class CustomWorld extends World {
  // ── 共用狀態 ──
  ids: Map<string, string> = new Map();
  memo: Map<string, unknown> = new Map();

  // ── 共用依賴 ──
  baseUrl: string = process.env.BASE_URL ?? 'http://localhost:3000';
  jwtHelper!: JwtHelper;

  // ── API-Actor / System-Actor 專用 ──
  lastResponse: Response | null = null;
  queryResult: unknown = null;
  prisma!: PrismaClient;

  // ── System-Actor 專用（Domain Service 直接呼叫） ──
  lastError: Error | null = null;
  lastResult: unknown = null;
  services: Record<string, { execute(command: unknown): Promise<unknown> }> = {};

  // ── UseCase-Actor 專用 ──
  useCaseParams: Record<string, string> = {};
  serviceStubs: Record<string, { execute: (...args: unknown[]) => Promise<unknown> }> = {};
  serviceCallOrder: string[] = [];
  serviceCalls: Record<string, { called: boolean; lastArgs: unknown[] }> = {};

  serviceSpy(serviceClass: string) {
    return this.serviceCalls[serviceClass] ?? { called: false, lastArgs: [] };
  }

  // ── Frontend-Actor 專用（Playwright） ──
  browser?: Browser;
  browserContext?: BrowserContext;
  page?: Page;
  targetPath?: string;
  private _hasNavigated = false;

  /**
   * 延遲導航 — 確保所有 API mock 都已註冊後才導航到目標頁面。
   *
   * Given 步驟設定 this.targetPath，When/Then 步驟呼叫此方法觸發實際導航。
   * 第一次呼叫會執行 page.goto()，後續呼叫為 no-op。
   */
  async ensureNavigated(): Promise<void> {
    if (this.targetPath && !this._hasNavigated && this.page) {
      await this.page.goto(`${this.baseUrl}${this.targetPath}`);
      this._hasNavigated = true;
    }
  }

  /**
   * 注入 auth token 到瀏覽器 localStorage。
   * 若 memo 中有 'authToken'，透過 addInitScript 在下次導航時寫入。
   */
  async injectAuthToken(): Promise<void> {
    const token = this.memo.get('authToken') as string | undefined;
    if (token && this.page) {
      await this.page.addInitScript((t: string) => {
        localStorage.setItem('authToken', t);
      }, token);
    }
  }

  /**
   * 重置前端狀態（每個 Scenario 開始時呼叫）。
   */
  resetFrontendState(): void {
    this.targetPath = undefined;
    this._hasNavigated = false;
  }
}

setWorldConstructor(CustomWorld);
