/**
 * Frontend-Actor 生命週期 Hooks — 管理 Playwright 瀏覽器的啟動與清理。
 *
 * 與 hooks.ts（User-Actor / System-Actor）分離，避免 API 測試啟動不必要的瀏覽器。
 * 透過 Cucumber profile 選擇性載入：
 *   - `default` profile → hooks.ts（DB + Server）
 *   - `frontend` profile → frontend-hooks.ts（Browser + catch-all route）
 *
 * 遵循開放封閉原則（OCP）：
 *   本檔案只依賴 Playwright 和 DeploymentStrategy 介面。
 */

import { Before, After, BeforeAll, AfterAll, setDefaultTimeout } from '@cucumber/cucumber';
import { chromium, Browser } from 'playwright';
import { CustomWorld } from './world';
import { DeploymentStrategy } from './deployment/deployment-strategy';
import { resolveDeploymentStrategy } from './deployment/resolve-deployment-strategy';
import { JwtHelperImpl } from './jwt-helper';

// 瀏覽器啟動 + Next.js dev server 需要較長時間
setDefaultTimeout(180_000);

// ══ 模組層級變數（整個測試 session 共用） ══
let browser: Browser;
let deploymentStrategy: DeploymentStrategy;

// ══ BeforeAll ══
// 啟動 Chromium 瀏覽器 + Next.js dev server
BeforeAll(async function () {
  deploymentStrategy = resolveDeploymentStrategy();
  await deploymentStrategy.prepare();

  browser = await chromium.launch({
    headless: process.env.HEADLESS !== 'false',
  });
});

// ══ Before（每個 Scenario） ══
// 建立新的 BrowserContext + Page，註冊 catch-all API route
Before(async function (this: CustomWorld) {
  // 注入瀏覽器資源
  this.browser = browser;
  this.browserContext = await browser.newContext();
  this.page = await this.browserContext.newPage();

  // 從 DeploymentStrategy 取得 base URL
  this.baseUrl = deploymentStrategy.getBaseUrl();

  // JWT helper
  this.jwtHelper = new JwtHelperImpl();

  // 重置共用狀態
  this.ids = new Map();
  this.memo = new Map();
  this.resetFrontendState();

  // catch-all route：未被 mock 的 API 請求永不回應
  // 確保每個 API 呼叫都被 Feature 的 Given 步驟顯式 mock
  await this.page.route('**/api/**', () => new Promise(() => {}));
});

// ══ After（每個 Scenario） ══
// 關閉 Page + BrowserContext
After(async function (this: CustomWorld) {
  if (this.page) {
    await this.page.close();
    this.page = undefined;
  }
  if (this.browserContext) {
    await this.browserContext.close();
    this.browserContext = undefined;
  }
});

// ══ AfterAll ══
// 關閉瀏覽器 + 清理 dev server
AfterAll(async function () {
  if (browser) {
    await browser.close();
  }
  await deploymentStrategy.cleanup();
});
