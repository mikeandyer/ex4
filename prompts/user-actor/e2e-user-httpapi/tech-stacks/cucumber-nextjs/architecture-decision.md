# Next.js E2E Test 技術架構決策文件（Cucumber-js 版本）

## 文件目的

本文件記錄了 E2E 測試的技術選型決策、架構設計和實作原則。
使用 **Cucumber-js** 作為 BDD 測試框架，搭配 **Next.js (App Router)** 作為後端框架。

---

## 專案初始化

### create-next-app 標準選項

使用 Next.js 官方 CLI 建立專案，選項如下：

```bash
npx create-next-app@latest ${NEXTJS_ROOT} \
  --typescript \
  --eslint \
  --tailwind \
  --src-dir \
  --app \
  --turbopack \
  --import-alias "@/*"
```

| 選項 | 值 | 說明 |
|------|------|------|
| TypeScript | Yes | 全專案使用 TypeScript |
| ESLint | Yes | ESLint 9 + flat config（`eslint.config.mjs`） |
| Tailwind CSS | Yes | 使用 Tailwind CSS |
| `src/` directory | Yes | 原始碼放在 `src/` 目錄下 |
| App Router | Yes | 使用 App Router（非 Pages Router） |
| Turbopack | Yes | 使用 Turbopack（Rust 編譯，開發更快） |
| Import alias | `@/*` | 路徑別名 `@/*` → `./src/*` |

**重要**：`tsconfig.json`、`package.json`、`next.config.ts` 等設定檔由 `create-next-app` 自動產生，不手動建立。

### 額外依賴安裝

`create-next-app` 僅包含 Next.js / React / TypeScript 基礎套件。
以下為本專案額外需要的 npm 套件：

**Production dependencies**：

```bash
cd ${NEXTJS_ROOT}

npm install prisma @prisma/client    # ORM + Client
npm install jsonwebtoken             # JWT 認證
```

**Dev dependencies**：

```bash
npm install -D @cucumber/cucumber          # BDD 測試框架
npm install -D testcontainers              # 測試容器基礎
npm install -D @testcontainers/postgresql  # PostgreSQL 測試容器
npm install -D ts-node                     # Cucumber-js 執行 TypeScript
npm install -D tsconfig-paths              # TypeScript path alias 支援
npm install -D @types/jsonwebtoken         # JWT 型別定義
npm install -D toml                        # TOML 設定檔解析
```

| 分類 | 套件 | 用途 |
|------|------|------|
| ORM | `prisma` | Prisma CLI（migrate, generate） |
| ORM | `@prisma/client` | Prisma Client（程式碼中使用） |
| 認證 | `jsonwebtoken` | JWT token 產生與驗證 |
| 認證 | `@types/jsonwebtoken` | TypeScript 型別定義 |
| BDD | `@cucumber/cucumber` | Cucumber-js 測試框架 |
| 測試 | `testcontainers` | Docker 容器管理（測試用） |
| 測試 | `@testcontainers/postgresql` | PostgreSQL 測試容器 |
| 工具 | `ts-node` | 讓 Cucumber-js 直接執行 .ts 檔案 |
| 工具 | `tsconfig-paths` | 讓 ts-node 解析 TypeScript path alias（`@support/*`） |
| 工具 | `toml` | 解析 `test-config.toml` 設定檔 |

### Prisma 初始化

安裝完依賴後，初始化 Prisma：

```bash
cd ${NEXTJS_ROOT}
npx prisma init --datasource-provider postgresql
```

此指令會自動產生：
- `prisma/schema.prisma` — Prisma Schema（之後須與 `erm.dbml` 同步）
- `.env` — 包含 `DATABASE_URL` 環境變數範例

### TypeScript 設定（tsconfig.json）

`create-next-app` 會自動產生 `tsconfig.json`，以下為預期的設定內容：

```json
{
  "compilerOptions": {
    "target": "ESNext",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [{ "name": "next" }],
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
```

**關鍵設定說明**：

| 設定 | 值 | 說明 |
|------|------|------|
| `target` | `ESNext` | 最新 ECMAScript 標準（實際轉譯由 SWC/Turbopack 處理） |
| `strict` | `true` | 啟用所有 TypeScript 嚴格型別檢查 |
| `module` | `esnext` | 使用 ES Modules |
| `moduleResolution` | `bundler` | Next.js bundler 解析策略 |
| `jsx` | `preserve` | JSX 由 Next.js 編譯器處理，TypeScript 不轉換 |
| `paths` | `@/* → ./src/*` | 路徑別名，對應 `--import-alias "@/*"` |
| `plugins` | `next` | Next.js TypeScript 插件（提供 App Router 型別支援） |

> **注意**：`create-next-app` 產生的預設 `target` 可能為 `ES2017`，建議手動調整為 `ESNext`。

### Cucumber-js 設定檔（cucumber.js）

在 `${NEXTJS_ROOT}/` 目錄下手動建立 `cucumber.js`，設定 feature/step 路徑和 TypeScript 支援：

```javascript
// ${NEXTJS_ROOT}/cucumber.js

// 指定 Cucumber 測試專用的 tsconfig（含 path alias）
process.env.TS_NODE_PROJECT = './tsconfig.cucumber.json';

module.exports = {
  default: {
    paths: ['../specs/features/**/*.feature'],
    require: [
      '../specs/features/support/**/*.ts',
      '../specs/features/steps/**/*.ts',
    ],
    requireModule: ['ts-node/register', 'tsconfig-paths/register'],
    format: ['progress-bar', 'html:reports/cucumber-report.html'],
    publishQuiet: true,
  },
};
```

| 設定 | 值 | 說明 |
|------|------|------|
| `paths` | `../specs/features/**/*.feature` | Feature 檔案位於專案根目錄的 `specs/`（相對於 `${NEXTJS_ROOT}/`） |
| `require` | `../specs/features/{support,steps}/**/*.ts` | 載入 support 和 step definitions |
| `requireModule` | `ts-node/register`, `tsconfig-paths/register` | 啟用 TypeScript 編譯和 path alias 解析 |
| `TS_NODE_PROJECT` | `./tsconfig.cucumber.json` | 指定 Cucumber 專用 tsconfig |

### Cucumber 專用 TypeScript 設定（tsconfig.cucumber.json）

在 `${NEXTJS_ROOT}/` 目錄下手動建立 `tsconfig.cucumber.json`，定義 `@support/*` path alias：

```json
{
  "extends": "./tsconfig.json",
  "compilerOptions": {
    "baseUrl": "..",
    "paths": {
      "@support/*": ["specs/features/support/*"]
    }
  },
  "include": ["../specs/**/*.ts"]
}
```

| 設定 | 值 | 說明 |
|------|------|------|
| `extends` | `./tsconfig.json` | 繼承 Next.js 的基礎 tsconfig |
| `baseUrl` | `..` | 設為專案根目錄（`${NEXTJS_ROOT}/` 的上一層） |
| `paths.@support/*` | `specs/features/support/*` | `@support/world` → `specs/features/support/world` |
| `include` | `../specs/**/*.ts` | 編譯範圍包含 specs 目錄所有 .ts 檔案 |

**用途**：所有 Step Definition 檔案使用 `import { CustomWorld } from '@support/world'` 而非脆弱的相對路徑 `../../support/world`。

---

## 技術棧總覽

| 技術面向 | 選擇 | 替代方案（未選用） |
|---------|------|------------------|
| BDD 框架 | **Cucumber-js** | Jest, Vitest, Playwright Test |
| HTTP Client | `fetch()` → Next.js dev server | supertest, testApiHandler |
| 資料庫 | PostgreSQL (Testcontainers) | MySQL, SQLite |
| ORM | Prisma | TypeORM, Drizzle, Knex |
| Schema 管理 | Prisma Migrate | 手動 SQL |
| 認證機制 | JWT Helper (簡化 class) | NextAuth.js |
| 測試隔離 | Truncate tables | Transaction rollback |
| 變數傳遞 | Cucumber World | — |
| 部署目標 | Strategy Pattern（DeploymentStrategy） | 寫死單一方式 |
| 資料庫基礎設施 | Strategy Pattern（DatabaseStrategy） | 寫死單一方式 |

---

## 專案結構

> 完整的專案目錄結構，請參閱以下 SSOT 檔案：
> - **共用結構**：`prompts/shared/project-structure.core.md`
> - **Next.js 特定結構**：`prompts/rules/tech-stacks/nextjs-typescript/project-structure.patterns.md`

---

## 詳細決策說明

### 1. BDD 框架：Cucumber-js

**選擇理由**：
- 原生支援 Gherkin 語法
- TypeScript 支援良好
- 與 Next.js 生態系統相容
- Step Definitions 結構清晰

**Cucumber-js 特點**：
- `support/hooks.ts` 管理測試生命週期
- `World` 物件在步驟間傳遞資料
- Step Definitions 使用 `Given`, `When`, `Then` 函式

---

### 2. 測試基礎設施：雙軸 Strategy Pattern

**設計原則**：開放封閉原則（OCP）— hooks.ts 和 config.ts 只依賴介面，不依賴任何具體實作。

測試基礎設施有兩個獨立的變化軸，各自用一個 Strategy Pattern 管理：

| 軸 | 介面 | 環境變數 | 職責 |
|----|------|---------|------|
| **軸一：資料庫** | `DatabaseStrategy` | `DATABASE_STRATEGY` | 資料庫在哪裡跑、用什麼資料庫 |
| **軸二：部署目標** | `DeploymentStrategy` | `DEPLOYMENT_STRATEGY` | 應用程式部署在哪裡（本機、Vercel、GKE） |

**架構總覽**：

```
hooks.ts（上下文 — 只依賴介面）
    │
    ├── DatabaseStrategy（軸一）
    │   ├── TestcontainersPostgresStrategy（預設）  ← strategies/database/
    │   └── CloudSqlPostgresStrategy               ← strategies/database/
    │
    └── DeploymentStrategy（軸二）
        ├── DevServerStrategy（預設）               ← strategies/deployment/
        ├── VercelStrategy                          ← strategies/deployment/
        └── GkeStrategy                             ← strategies/deployment/
```

> 每個具體策略的完整實作請參照 `strategies/` 子目錄下的 `.patterns.md` 檔案。
> 新增策略只需新增一個 `.patterns.md` 檔案，本文件零修改（OCP）。

兩個軸可以自由組合：

```
DATABASE_STRATEGY          DEPLOYMENT_STRATEGY  使用場景
───────────────────────    ──────────────────   ──────────────────────
testcontainers-postgres  × dev-server         本機開發（預設）
testcontainers-postgres  × vercel             Preview 部署驗證
cloudsql-postgres        × dev-server         Cloud SQL 本機測試
cloudsql-postgres        × gke               Staging / Production 環境
cloudsql-postgres        × vercel             Cloud SQL + Vercel 組合
```

---

#### 軸一：DatabaseStrategy 介面

```typescript
// specs/features/support/database/database-strategy.ts

export interface DatabaseStrategy {
  start(): Promise<void>;        // 啟動基礎設施 + 執行 migrations
  getClient(): PrismaClient;     // 取得 ORM Client
  truncate(): Promise<void>;     // 清空資料表（每個 Scenario 後）
  stop(): Promise<void>;         // 關閉連線 + 停止基礎設施
}
```

#### 軸二：DeploymentStrategy 介面

```typescript
// specs/features/support/deployment/deployment-strategy.ts

export interface DeploymentStrategy {
  prepare(): Promise<void>;      // 準備部署目標（啟動 dev server 或驗證遠端 URL）
  getBaseUrl(): string;          // 取得應用程式 URL
  cleanup(): Promise<void>;      // 清理資源（停止 dev server 或 no-op）
}
```

#### Strategy Factory（resolve pattern）

兩個軸都使用相同的 Registry 模式。新增策略只需在 registry 加一行：

```typescript
// resolve-*-strategy.ts（兩軸同構）

const registry: Record<string, () => XxxStrategy> = {
  'strategy-name': () => new ConcreteStrategy(),
  // 新增策略只需在此加一行
};

export function resolveXxxStrategy(): XxxStrategy {
  const name = config.xxx.strategy;  // 從 config 讀取策略名稱
  return registry[name]();
}
```

#### hooks.ts（上下文 — 只依賴兩個介面，永不修改）

```typescript
// specs/features/support/hooks.ts

let dbStrategy: DatabaseStrategy;
let deploymentStrategy: DeploymentStrategy;

BeforeAll(async () => {
  dbStrategy = resolveDatabaseStrategy();
  deploymentStrategy = resolveDeploymentStrategy();
  await dbStrategy.start();
  await deploymentStrategy.prepare();
});

Before(function (this: CustomWorld) {
  this.prisma = dbStrategy.getClient();
  this.baseUrl = deploymentStrategy.getBaseUrl();
});

After(async () => {
  await dbStrategy.truncate();
});

AfterAll(async () => {
  await deploymentStrategy.cleanup();
  await dbStrategy.stop();
});
```

---

### 3. 設定管理：test-config.toml + config.ts（OCP 設計）

**設計原則**：config.ts 使用 `options: Record<string, unknown>` 動態傳遞策略參數。新增策略時 config.ts 零修改。

**覆蓋優先順序**：環境變數 > TOML 檔案 > 策略內部硬編碼預設值

```
Strategy 實作
    │ config.deployment.options（泛型 bag，由策略自行定義型別）
    ▼
config.ts（動態讀取 raw[axis][strategyName]）
    │
    ├── 1. 環境變數（最高優先：CI/CD 或 per-run 覆蓋）
    ├── 2. test-config.toml 子表（專案級預設值，提交至 Git）
    └── 3. 策略硬編碼預設值（最低優先：保底）
```

**TestConfig 介面（永不修改）**：

```typescript
export interface TestConfig {
  paths: { nextjsRoot: string };
  database: {
    strategy: string;
    options: Record<string, unknown>;  // 動態傳遞給策略
  };
  deployment: {
    strategy: string;
    options: Record<string, unknown>;  // 動態傳遞給策略
  };
  auth: { jwtSecret: string; tokenExpiry: number };
}
```

**loadConfig() 核心機制**：

```typescript
const dbStrategy = process.env.DATABASE_STRATEGY ?? raw.database?.strategy ?? 'testcontainers-postgres';
const deploymentStrategy = process.env.DEPLOYMENT_STRATEGY ?? raw.deployment?.strategy ?? 'dev-server';

return {
  database: {
    strategy: dbStrategy,
    options: (raw.database?.[dbStrategy] as Record<string, unknown>) ?? {},
    //                      ^^^^^^^^^^^^^ 動態讀取 [database.<策略名稱>] 子表
  },
  deployment: {
    strategy: deploymentStrategy,
    options: (raw.deployment?.[deploymentStrategy] as Record<string, unknown>) ?? {},
  },
  // ...
};
```

**TOML 設定檔（OCP 子表結構）**：

```toml
# test-config.toml — 每個策略的參數放在 [axis.<策略名稱>] 子表
# 新增策略只需新增子表，config.ts 零修改

[paths]
nextjs_root = "wpnext"

[auth]
jwt_secret   = "test-secret"
token_expiry = 3600

[database]
strategy = "testcontainers-postgres"

[database.testcontainers-postgres]
postgres_image = "postgres:15"

[database.cloudsql-postgres]
database_url   = ""
run_migrations = true

[deployment]
strategy = "dev-server"

[deployment.dev-server]
port                  = 3000
health_check_timeout  = 30000
health_check_interval = 500

[deployment.vercel]
deployment_url = ""

[deployment.gke]
namespace = "test"
manifest  = "k8s/test-deployment.yaml"
```

**策略內部型別定義範例**：

```typescript
// 每個策略自行定義選項型別，config.ts 不需知道
interface DevServerOptions {
  port?: number;
  health_check_timeout?: number;
  health_check_interval?: number;
}

export class DevServerStrategy implements DeploymentStrategy {
  private get options(): DevServerOptions {
    return config.deployment.options as DevServerOptions;
  }
  // ...
}
```

---

### 4. HTTP Client：fetch() + 真實 HTTP

**選擇理由**：
- Step Definitions 使用 `fetch(this.baseUrl + path)` 發送真實 HTTP 請求
- `this.baseUrl` 由 `DeploymentStrategy.getBaseUrl()` 提供，測試不寫死 URL
- 真實 HTTP 請求更貼近 Production 行為（含 middleware、headers、routing 等）
- 對應 ex3 Python 版本中 `requests.post(f"{base_url}/api/...")` 的模式

---

### 5. 認證機制：JWT Helper

**實作方式**：

```typescript
// specs/features/helpers/jwtHelper.ts

import jwt from 'jsonwebtoken';

export class JwtHelper {
  constructor(private readonly secretKey: string = 'test-secret') {}

  generateToken(userId: string): string {
    return jwt.sign(
      { sub: userId, exp: Math.floor(Date.now() / 1000) + 3600 },
      this.secretKey,
    );
  }
}
```

---

### 6. 測試隔離：Truncate Tables

**實作方式**：由 `DatabaseStrategy.truncate()` 負責，hooks.ts 不直接操作資料庫。

```typescript
// TestcontainersPostgresStrategy.truncate() 內部邏輯：

async truncate(): Promise<void> {
  const tables = await this.prisma.$queryRaw<{ tablename: string }[]>`
    SELECT tablename FROM pg_tables WHERE schemaname = 'public'
  `;
  for (const { tablename } of tables) {
    if (tablename !== '_prisma_migrations') {
      await this.prisma.$executeRawUnsafe(`TRUNCATE TABLE "${tablename}" CASCADE`);
    }
  }
}
```

> 使用動態查詢 `pg_tables` 而非寫死表名，新增資料表時不需修改清理邏輯。

---

### 7. World 狀態管理

```typescript
// specs/features/support/world.ts

import { World, setWorldConstructor } from '@cucumber/cucumber';
import { PrismaClient } from '@prisma/client';
import { JwtHelper } from '../helpers/jwtHelper';

export class CustomWorld extends World {
  prisma!: PrismaClient;
  jwtHelper!: JwtHelper;

  lastResponse: Response | null = null;
  lastError: Error | null = null;
  queryResult: any = null;
  ids: Record<string, string> = {};
  memo: Record<string, any> = {};
}

setWorldConstructor(CustomWorld);
```

---

## 測試執行流程

### 1. 環境啟動（BeforeAll）

```
Cucumber-js 啟動
  ↓
resolveDatabaseStrategy()          ← 根據 DATABASE_STRATEGY 環境變數選擇資料庫策略
  ↓
dbStrategy.start()                 ← DatabaseStrategy 負責：
  ├── 啟動 PostgreSQL Container (Testcontainers)
  ├── 設定 DATABASE_URL
  ├── 執行 Prisma Migrate Deploy
  └── 建立 PrismaClient
  ↓
resolveDeploymentStrategy()        ← 根據 DEPLOYMENT_STRATEGY 環境變數選擇部署策略
  ↓
deploymentStrategy.prepare()       ← DeploymentStrategy 負責：
  ├── 啟動 Next.js dev server（或驗證遠端部署 URL）
  └── 等待應用程式 ready
```

### 2. 測試執行（Before / After）

```
Scenario 開始
  ↓
Before:
  - this.prisma = dbStrategy.getClient()       ← 從 DatabaseStrategy 取得 ORM Client
  - this.baseUrl = deploymentStrategy.getBaseUrl()  ← 從 DeploymentStrategy 取得 URL
  - 建立 JwtHelper
  - 初始化 World 狀態（lastResponse, ids, memo 歸零）
  ↓
執行 Step Definitions
  - fetch(this.baseUrl + '/api/posts')          ← 真實 HTTP 請求到 Next.js 伺服器
  ↓
After:
  - dbStrategy.truncate()                       ← DatabaseStrategy 負責清空資料表
  ↓
Scenario 結束
```

### 3. 環境清理（AfterAll）

```
所有測試完成
  ↓
deploymentStrategy.cleanup()       ← DeploymentStrategy 負責：
  └── 停止 Next.js dev server（或 no-op for Vercel/GKE）
  ↓
dbStrategy.stop()                  ← DatabaseStrategy 負責：
  ├── 中斷 Prisma 連線
  └── 停止 Docker 容器
```

---

## 測試指令

```bash
# 預設（testcontainers-postgres × dev-server）
npx cucumber-js --tags "not @ignore"

# 執行特定 feature
npx cucumber-js specs/features/api-endpoint/posts/posts-create-post.feature

# Vercel Preview 部署驗證
DEPLOYMENT_STRATEGY=vercel VERCEL_URL=https://my-app.vercel.app npx cucumber-js --tags "not @ignore"

# GKE Staging 環境
DATABASE_STRATEGY=cloudsql-postgres DEPLOYMENT_STRATEGY=gke DATABASE_URL=postgresql://... npx cucumber-js --tags "not @ignore"

# Cloud SQL + 本機 dev server
DATABASE_STRATEGY=cloudsql-postgres DATABASE_URL=postgresql://... npx cucumber-js --tags "not @ignore"
```

---

## 文件資訊

- **適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
- **建立日期**：2026-02-20
- **參考來源**：WordPress CMS Rebuild 專案
