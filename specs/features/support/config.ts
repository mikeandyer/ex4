/**
 * 測試基礎設施設定模組 — 從 test-config.toml 讀取配置。
 *
 * 覆蓋優先順序：環境變數 > TOML 檔案 > 硬編碼預設值
 *
 * OCP 設計：
 *   本模組只負責共用設定（paths、auth）與策略選擇（strategy 欄位）。
 *   每個策略的參數以 options: Record<string, unknown> 原封傳遞，
 *   由策略自行定義型別並解讀。
 *   新增策略時本檔案零修改。
 */

import fs from 'fs';
import path from 'path';
import toml from 'toml';

// ══ 型別定義 ══

export interface TestConfig {
  paths: {
    /** Next.js 專案根目錄（絕對路徑，已解析） */
    nextjsRoot: string;
  };
  database: {
    /** DatabaseStrategy 名稱 */
    strategy: string;
    /** 該策略的 TOML 子表（由策略自行解釋） */
    options: Record<string, unknown>;
  };
  deployment: {
    /** DeploymentStrategy 名稱 */
    strategy: string;
    /** 該策略的 TOML 子表（由策略自行解釋） */
    options: Record<string, unknown>;
  };
  auth: {
    /** JWT 簽章密鑰 */
    jwtSecret: string;
    /** Token 有效期（秒） */
    tokenExpiry: number;
  };
}

// ══ 找到專案根目錄 ══

function findProjectRoot(): string {
  let dir = __dirname;
  while (dir !== path.dirname(dir)) {
    if (fs.existsSync(path.join(dir, 'test-config.toml'))) {
      return dir;
    }
    dir = path.dirname(dir);
  }
  throw new Error(
    `找不到 test-config.toml（從 ${__dirname} 向上搜尋至檔案系統根目錄）`,
  );
}

// ══ 載入並合併設定 ══

function loadConfig(): TestConfig {
  const projectRoot = findProjectRoot();
  const configPath = path.join(projectRoot, 'test-config.toml');
  const raw = toml.parse(fs.readFileSync(configPath, 'utf-8'));

  // 讀取策略名稱（環境變數優先）
  const dbStrategy =
    process.env.DATABASE_STRATEGY
    ?? raw.database?.strategy
    ?? 'testcontainers-postgres';

  const deploymentStrategy =
    process.env.DEPLOYMENT_STRATEGY
    ?? raw.deployment?.strategy
    ?? 'dev-server';

  return {
    paths: {
      nextjsRoot: path.resolve(
        projectRoot,
        process.env.NEXTJS_ROOT ?? raw.paths?.nextjs_root ?? 'wpnext',
      ),
    },
    database: {
      strategy: dbStrategy,
      // 動態讀取 [database.<策略名稱>] 子表，原封傳遞給策略
      options: (raw.database?.[dbStrategy] as Record<string, unknown>) ?? {},
    },
    deployment: {
      strategy: deploymentStrategy,
      // 動態讀取 [deployment.<策略名稱>] 子表，原封傳遞給策略
      options: (raw.deployment?.[deploymentStrategy] as Record<string, unknown>) ?? {},
    },
    auth: {
      jwtSecret:
        process.env.JWT_SECRET ?? raw.auth?.jwt_secret ?? 'test-secret',
      tokenExpiry: Number(raw.auth?.token_expiry ?? 3600),
    },
  };
}

/** 測試設定單例 — 整個測試 session 共用。 */
export const config: TestConfig = loadConfig();
