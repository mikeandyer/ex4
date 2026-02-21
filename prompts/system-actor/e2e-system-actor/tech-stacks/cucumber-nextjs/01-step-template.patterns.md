# 01 - Feature-to-Step-Definition Template: Code Patterns

## cucumber-js Import 與函式語法

```typescript
import { Given, When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';
```

### 函式範例

```typescript
Given('系統中有以下網站：', async function (this: CustomWorld, table: DataTable) {
  // ...
});

When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  // ...
});

Then('網站 {string} 的 status 應為 {string}', async function (this: CustomWorld, websiteId: string, expectedStatus: string) {
  // ...
});
```

---

## 函數簽名

```typescript
When('...', async function (this: CustomWorld, ...params) {
  // 第一個隱含參數是 this (World 物件)
  // 後接從 pattern 解析的參數
});
```

**重要**：必須使用 `function` 關鍵字（非箭頭函式 `=>`），否則 `this` 不會綁定到 World 物件。

---

## World 狀態欄位（System-Actor E2E 版本）

```typescript
// ${FEATURE_DIR}/support/world.ts

import { World, setWorldConstructor } from '@cucumber/cucumber';
import { PrismaClient } from '@prisma/client';

export class CustomWorld extends World {
  // 狀態
  lastError: Error | null = null;       // When 寫入（Error）、Then 讀取
  lastResult: unknown = null;           // When 寫入（Service 回傳值）、Then 讀取
  domainEvents: DomainEvent[] = [];     // Service emit 的事件自動收集
  ids: Map<string, string> = new Map(); // 名稱 → ID 映射
  memo: Map<string, unknown> = new Map(); // 其他臨時狀態

  // 依賴
  prisma!: PrismaClient;                      // Prisma Client
  eventCollector!: InMemoryEventCollector;     // 事件收集器
  repos!: {                                    // Repositories
    website: WebsiteRepository;
    deployment: DeploymentRepository;
    deploymentLog: DeploymentLogRepository;
  };
  services!: {                                 // Domain Services
    provisionInfrastructure: ProvisionInfrastructureService;
    installWordPress: InstallWordPressService;
    configureWordPress: ConfigureWordPressService;
    configureDns: ConfigureDNSService;
  };
  external!: {                                 // External Service Fakes
    infrastructure: FakeInfrastructure;
    wordpress: FakeWordPress;
    dns: FakeDNS;
  };
}

setWorldConstructor(CustomWorld);
```

---

## cucumber-js 參數語法

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';

// 字串參數：使用 {string}，Gherkin 中用引號
When(
  '系統為網站 {string} 配置基礎設施，CPU {int} 核、記憶體 {string}、儲存 {string}，類型 {string}',
  async function (
    this: CustomWorld,
    websiteId: string,
    cpu: number,
    memory: string,
    storage: string,
    infraType: string,
  ) {
    // websiteId: string (自動解析)
    // cpu: number (由 {int} 指定)
    // memory: string, storage: string, infraType: string
  },
);

// 參數類型標記：
// {string}  - 字串（Gherkin 中用引號包裹）
// {int}     - 整數
// {float}   - 浮點數
// {word}    - 單字（不含空格）
```

---

## DataTable / DocString

```typescript
import { DataTable } from '@cucumber/cucumber';

// DataTable
Given('系統中有以下網站：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes(); // Array<Record<string, string>>
  for (const row of rows) {
    const websiteId = row['websiteId'];
    const siteName = row['siteName'];
    // ...
  }
});

// DocString
Given('網站 {string} 的設定為：', async function (this: CustomWorld, websiteId: string, docString: string) {
  const config = docString;
  // ...
});
```

---

## 掃描現有 Step Definitions 指令

```bash
# 列出所有現有的 Step Definition 檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.ts"

# 或使用 grep 搜尋所有 Given, When, Then
grep -r "Given\|When\|Then" ${STEP_DEFINITIONS_DIR}/
```

---

## 常見 Step Definition 範例（System-Actor E2E 版本）

### Aggregate Given（建立前置資料 - 寫入 DB）

```typescript
// ${STEP_DEFINITIONS_DIR}/aggregate-given/website.ts

import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('系統中有以下網站：', async function (this: CustomWorld, table: DataTable) {
  /**
   * TODO: [事件風暴部位: Aggregate - Website]
   * TODO: 參考 Aggregate-Given-Handler.md 實作
   * TODO: 使用 Prisma 寫入真實 PostgreSQL
   * TODO: 參考 Aggregate/Table: websites
   */
});
```

### Aggregate Given（外部服務狀態設定）

```typescript
// ${STEP_DEFINITIONS_DIR}/aggregate-given/wordpress-status.ts

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('網站 {string} 的 WordPress 狀態為 {string}', async function (this: CustomWorld, websiteId: string, status: string) {
  /**
   * TODO: [事件風暴部位: External Service State - WordPress]
   * TODO: 參考 Aggregate-Given-Handler.md 實作
   * TODO: 設定 this.external.wordpress 的 Fake 狀態
   */
});
```

### System Command（直接呼叫 Domain Service）

```typescript
// ${STEP_DEFINITIONS_DIR}/system-commands/configure-dns.ts

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  /**
   * TODO: [事件風暴部位: System Command - ConfigureDNS]
   * TODO: 參考 System-Command-Handler.md 實作
   * TODO: 從 this.services 取得 Domain Service
   * TODO: 使用 try/catch 呼叫 service.execute()
   */
});
```

### Success/Failure（驗證 Exception 狀態）

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/success.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then('操作成功', async function (this: CustomWorld) {
  /**
   * TODO: 參考 Success-Failure-Handler.md 實作
   * TODO: 驗證 this.lastError === null
   */
});
```

### Aggregate Then（驗證 DB 狀態）

```typescript
// ${STEP_DEFINITIONS_DIR}/aggregate-then/website-status.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then('網站 {string} 的 status 應為 {string}', async function (this: CustomWorld, websiteId: string, expectedStatus: string) {
  /**
   * TODO: [事件風暴部位: Aggregate - Website]
   * TODO: 參考 Aggregate-Then-Handler.md 實作
   * TODO: 使用 Prisma 從 PostgreSQL 查詢驗證
   * TODO: 參考 Aggregate/Table: websites
   */
});
```

### Event Then（驗證領域事件）

```typescript
// ${STEP_DEFINITIONS_DIR}/event-then/deployment-completed.ts

import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then('應觸發 DeploymentCompleted 事件：', async function (this: CustomWorld, table: DataTable) {
  /**
   * TODO: [事件風暴部位: Domain Event - DeploymentCompleted]
   * TODO: 參考 Event-Then-Handler.md 實作
   * TODO: 從 this.domainEvents 取得事件
   * TODO: 驗證事件類型與欄位
   */
});
```

---

## Step Definition 自動載入

cucumber-js 會自動掃描 `--require` 指定的目錄中所有 `.ts` 檔案，不需要像 Behave 的 `__init__.py` 手動匯入。

在 `cucumber.js` 設定檔中指定：

```javascript
// cucumber.js
module.exports = {
  default: {
    require: ['${STEP_DEFINITIONS_DIR}/**/*.ts', '${FEATURE_DIR}/support/**/*.ts'],
    requireModule: ['ts-node/register'],
    format: ['progress-bar'],
  },
};
```

若新建了 `${STEP_DEFINITIONS_DIR}/system-commands/configure-dns.ts`，
cucumber-js 會自動偵測並載入，無需手動註冊。

---

## 專案結構

> 通用結構請參閱：
> - **共用結構**：`prompts/shared/project-structure.core.md`
> - **Next.js 特定結構**：`prompts/rules/tech-stacks/nextjs-typescript/project-structure.patterns.md`

**System-Actor 領域範例**（.ts 副檔名）：

```
${SRC_DIR}/services/
├── website-service.ts           # User-Actor Service（已存在）
└── ${SERVICE_MODULE}/           # System-Actor Domain Services
    ├── index.ts
    ├── provision-infrastructure-service.ts
    ├── install-wordpress-service.ts
    ├── configure-wordpress-service.ts
    └── configure-dns-service.ts

${SRC_DIR}/ports/                # Port Interfaces
├── event-collector.ts           # EventCollector + DomainEvent
├── infrastructure-port.ts       # InfrastructurePort
├── wordpress-port.ts            # WordPressPort
└── dns-port.ts                  # DNSPort

${HELPERS_DIR}/                  # 測試輔助工具（Fake 實作）
├── in-memory-event-collector.ts
├── fake-infrastructure.ts
├── fake-wordpress.ts
└── fake-dns.ts
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
