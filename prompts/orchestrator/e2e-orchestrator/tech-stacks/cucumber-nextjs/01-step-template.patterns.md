# 01 Step Templates — Code Patterns (cucumber-nextjs)

> 對應核心文件：`01-Orchestrator-Step-Templates.core.md`

## 掃描現有 Step Definitions

```bash
# 列出所有現有的 Step Definition 檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.ts"

# 搜尋所有已定義的 step patterns
grep -r "Given\|When\|Then" ${STEP_DEFINITIONS_DIR}/ --include="*.ts"
```

## cucumber-js Step Definition 語法

### R5: 使用 cucumber-js 原生語法
使用 `import { Given, When, Then } from '@cucumber/cucumber'`，函式使用 `function` 關鍵字。

### R8: 註冊新 Step Definition 到 barrel file
每個新建的 Bridge Step 檔案必須在對應目錄的 `index.ts` 中匯出。

### R9: 目錄初始化
新建的目錄（`orchestrator-commands/`、`orchestrator-given/`、`orchestrator-then/`、`orchestrator-query/`）需要建立 `index.ts`。

---

## Pattern 1.1: Bridge Given 樣板

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 的基礎設施狀態為 {string}', async function (this: CustomWorld, websiteName: string, status: string) {
  /**
   * TODO: [事件風暴部位: Bridge Given - Infrastructure State]
   * TODO: 參考 Bridge-Given-Handler.md 實作
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 設定 this.external.infrastructure 的 Fake 狀態
   */
});
```

## Pattern 1.2: Setup Given 樣板

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('使用者 {string} 已建立網站，名稱 {string}，產業 {string}', async function (this: CustomWorld, userName: string, name: string, industry: string) {
  /**
   * TODO: [事件風暴部位: Setup Given - Direct Website Creation]
   * TODO: 取得 userId（從 this.ids.get(userName)）
   * TODO: 直接呼叫 WebsiteService.execute()（不透過 API，不觸發自動部署）
   * TODO: 將 website.id 存入 this.ids.set(name, website.id)
   */
});
```

## Pattern 1.3: Prerequisite Given 樣板

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 已完成部署前置步驟至 {string}', async function (this: CustomWorld, websiteName: string, targetStep: string) {
  /**
   * TODO: [事件風暴部位: Prerequisite Given - Advance Deployment State]
   * TODO: 參考 Bridge-Given-Handler.md Pattern B 實作
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 依序呼叫 Domain Services 推進狀態至 targetStep
   */
});
```

## Pattern 1.4: Global State Given 樣板

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('共享 MySQL 狀態為 {string}', async function (this: CustomWorld, status: string) {
  /**
   * TODO: [事件風暴部位: Global State Given - MySQL Availability]
   * TODO: 參考 Bridge-Given-Handler.md Pattern C 實作
   * TODO: 設定 this.external.mysql 的全域 Fake 狀態
   */
});
```

## Pattern 2.1: Bridge Command 樣板

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統對已建立的網站 {string} 執行部署流程，CPU {int} 核、記憶體 {string}、儲存 {string}，類型 {string}', async function (this: CustomWorld, websiteName: string, cpu: number, memory: string, storage: string, infraType: string) {
  /**
   * TODO: [事件風暴部位: Orchestrator Command - DeploymentPipeline]
   * TODO: 參考 Bridge-Command-Handler.md 實作
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 呼叫 this.services.deploymentPipeline.execute()
   */
});
```

## Pattern 2.2: Bridge Query 樣板

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('查詢已建立的網站 {string} 的部署日誌', async function (this: CustomWorld, websiteName: string) {
  /**
   * TODO: [事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]
   * TODO: 參考 Bridge-Query-Handler.md 實作
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 呼叫 this.apiClient.get() 查詢 API
   */
});
```

## Pattern 3.1: Error Message Then 樣板

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { expect } from 'chai';

Then('操作失敗，錯誤訊息包含 {string}', async function (this: CustomWorld, expectedMessage: string) {
  /**
   * TODO: [事件風暴部位: Error Message Then - Operation Failure with Message]
   * TODO: 參考 Success-Failure-Handler.md 實作（擴展版本）
   * TODO: 驗證 this.lastError !== null
   * TODO: 驗證 this.lastError.message 包含 expectedMessage
   */
});
```

## Pattern 3.2: Bridge Aggregate Then — 非空值驗證 樣板

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { expect } from 'chai';

Then('已建立的網站 {string} 的 {string} 應為非空值', async function (this: CustomWorld, websiteName: string, fieldName: string) {
  /**
   * TODO: [事件風暴部位: Bridge Aggregate Then - Non-null Verification]
   * TODO: 參考 Aggregate-Then-Handler.md 實作（Bridge 版本）
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 使用 Repository 查詢 DB
   * TODO: camelCase → snake_case 映射後 assert not null
   */
});
```

## Pattern 3.3: Bridge Aggregate Then — 精確值驗證 樣板

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { expect } from 'chai';

Then('已建立的網站 {string} 的 {string} 應為 {string}', async function (this: CustomWorld, websiteName: string, fieldName: string, expectedValue: string) {
  /**
   * TODO: [事件風暴部位: Bridge Aggregate Then - Exact Value Verification]
   * TODO: 參考 Aggregate-Then-Handler.md 實作（Bridge 版本）
   * TODO: 從 this.ids.get(websiteName) 查找動態 ID
   * TODO: 使用 Repository 查詢 DB
   * TODO: camelCase 映射後 assert === expectedValue
   */
});
```

---

## Output 檔案結構

```
${STEP_DEFINITIONS_DIR}/
├── orchestrator-commands/               # Bridge Command Steps
│   ├── index.ts
│   ├── deployment-pipeline.ts           # When('系統對已建立的網站 "..." 執行部署流程...')
│   ├── install-wordpress-pipeline.ts    # When('系統對已建立的網站 "..." 執行 InstallWordPress 子管線')
│   └── configure-dns-pipeline.ts        # When('系統對已建立的網站 "..." 執行 ConfigureDNS 子管線')
├── orchestrator-given/                  # Setup + Bridge + Prerequisite + Global State
│   ├── index.ts
│   ├── setup-website.ts                 # Setup Given: 直接建立網站
│   ├── prerequisite-deployment-step.ts  # Prerequisite Given: 推進部署階段
│   ├── infrastructure-status.ts         # Pattern A: 基礎設施狀態
│   ├── dns-record-conflict.ts           # Pattern A: DNS 記錄衝突
│   ├── nginx-route-conflict.ts          # Pattern A: Nginx 路由衝突
│   ├── dns-access-status.ts             # Pattern A: DNS 存取驗證狀態
│   ├── mysql-global-status.ts           # Pattern C: MySQL 全域狀態
│   ├── docker-global-status.ts          # Pattern C: Docker 全域狀態
│   ├── cloudflare-api-status.ts         # Pattern C: Cloudflare API 狀態
│   ├── cloudflare-tunnel-status.ts      # Pattern C: Cloudflare Tunnel 狀態
│   ├── nginx-global-status.ts           # Pattern C: Nginx 全域狀態
│   └── wordpress-health-status.ts       # Pattern C: WordPress 健康檢查狀態
├── orchestrator-then/                   # Bridge Aggregate Then Steps
│   ├── index.ts
│   ├── bridge-aggregate-non-null.ts     # Then('已建立的網站 "..." 的 X 應為非空值')
│   └── bridge-aggregate-exact.ts        # Then('已建立的網站 "..." 的 X 應為 "Y"')
├── common-then/                         # (新增到既有目錄)
│   └── failure-with-message.ts          # Then('操作失敗，錯誤訊息包含 "..."')
└── orchestrator-query/                  # Bridge Query Steps
    ├── index.ts
    └── query-deployment-logs.ts         # When('查詢已建立的網站 "..." 的部署日誌')
```

## 已存在步驟對比範例

```
已存在的步驟（直接重用）:
- Given user "Alice" authenticates successfully     → aggregate-given/authenticate-user.ts
- When user "Alice" creates a website...            → commands/create-website-with-details.ts
- Then the operation succeeds                       → common-then/operation-succeeds.ts
- And website "My Blog" status should be "..."      → aggregate-then/website-status.ts
- Then 操作成功                                     → common-then/success.ts
- When user "Alice" queries website "My Blog"       → query/query-website-by-name.ts
- Then 回應中應包含：                                → readmodel-then/response-should-contain.ts
- Then 日誌應包含：                                  → readmodel-then/log-should-contain.ts

需要新增的步驟（Bridge Command）:
- When 系統對已建立的網站 "..." 執行部署流程...        → 需 Bridge-Command-Handler
- When 系統對已建立的網站 "..." 執行 InstallWordPress 子管線 → 需 Bridge-Command-Handler
- When 查詢已建立的網站 "..." 的部署日誌               → 需 Bridge-Query-Handler

需要新增的步驟（Setup / Prerequisite / Bridge Given）:
- Given 使用者 "..." 已建立網站，名稱 "..."，產業 "..."    → Setup Given
- Given 已建立的網站 "..." 已完成部署前置步驟至 ...         → Prerequisite Given（Pattern B）
- Given 已建立的網站 "..." 的基礎設施狀態為 "..."          → Bridge Given（Pattern A）

需要新增的步驟（Global State Given）:
- Given 共享 MySQL 狀態為 "..."                            → Global State Given（Pattern C）
- Given Docker Engine 狀態為 "..."                         → Global State Given（Pattern C）
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
