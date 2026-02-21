/**
 * Cucumber-js 生命週期 Hooks — 管理測試環境的啟動與清理。
 *
 * 對應 ex3 Python 版本的 environment.py：
 *   BeforeAll  = before_all()
 *   Before     = before_scenario()
 *   After      = after_scenario()
 *   AfterAll   = after_all()
 *
 * 遵循開放封閉原則（OCP）：
 *   本檔案只依賴 DatabaseStrategy 和 DeploymentStrategy 介面，不依賴任何具體實作。
 *   切換策略只需設定環境變數（DATABASE_STRATEGY、DEPLOYMENT_STRATEGY），本檔案零修改。
 */

import { Before, After, BeforeAll, AfterAll, setDefaultTimeout } from '@cucumber/cucumber';

// 測試基礎設施啟動需要較長時間（Testcontainers + Next.js dev server）
setDefaultTimeout(180_000);
import { CustomWorld } from './world';
import { DatabaseStrategy } from './database/database-strategy';
import { resolveDatabaseStrategy } from './database/resolve-database-strategy';
import { DeploymentStrategy } from './deployment/deployment-strategy';
import { resolveDeploymentStrategy } from './deployment/resolve-deployment-strategy';
import { JwtHelperImpl } from './jwt-helper';

// ══ 模組層級變數（整個測試 session 共用） ══
let dbStrategy: DatabaseStrategy;
let deploymentStrategy: DeploymentStrategy;

// ══ BeforeAll = before_all() ══
// 給 5 分鐘：testcontainers + Next.js 冷啟動（清除 .next/ 後的首次全量編譯）
BeforeAll({ timeout: 300_000 }, async function () {
  dbStrategy = resolveDatabaseStrategy();
  deploymentStrategy = resolveDeploymentStrategy();
  await dbStrategy.start();
  await deploymentStrategy.prepare();
});

// ══ Before = before_scenario() ══
Before(async function (this: CustomWorld) {
  // 將 Strategy 提供的資源注入到 World
  // 對應 ex3: context.db_session = _SessionLocal()
  this.prisma = dbStrategy.getClient();

  // 從 DeploymentStrategy 取得 base URL
  this.baseUrl = deploymentStrategy.getBaseUrl();

  // 對應 ex3: context.jwt_helper = JwtHelper()
  this.jwtHelper = new JwtHelperImpl();

  // 狀態歸零（確保每個 Scenario 從乾淨的狀態開始）
  this.lastResponse = null;
  this.queryResult = null;
  this.ids = new Map();
  this.memo = new Map();
});

// ══ After = after_scenario() ══
After(async function (this: CustomWorld) {
  // 清空所有資料表（Strategy 負責具體的 TRUNCATE 邏輯）
  await dbStrategy.truncate();
});

// ══ AfterAll = after_all() ══
AfterAll(async function () {
  // 清理順序：先清理部署目標，再停資料庫
  await deploymentStrategy.cleanup();
  await dbStrategy.stop();
});
