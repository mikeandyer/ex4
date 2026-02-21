# 01 - Feature-to-Step-Definition Template: Code Patterns (Cucumber-js + Next.js)

## Tech Stack

- TypeScript + Cucumber-js + Next.js (App Router) + Prisma

## cucumber-js Import 與函式語法

```typescript
import { Given, When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';
```

### 函式範例

```typescript
Given('系統中有以下用戶：', async function (this: CustomWorld, table: DataTable) {
  // ...
});

When('用戶 {string} 建立網站，名稱為 {string}', async function (this: CustomWorld, userName: string, siteName: string) {
  // ...
});

Then('操作成功', async function (this: CustomWorld) {
  // ...
});
```

**重要**：必須使用 `function` 關鍵字（非箭頭函式 `=>`），否則 `this` 不會綁定到 World 物件。

---

## 函數簽名

```typescript
When('...', async function (this: CustomWorld, ...params) {
  // 第一個隱含參數是 this (World 物件)
  // 後接從 pattern 解析的參數
});
```

---

## World 狀態欄位（User-Actor E2E 版本）

```typescript
// ${ALL_FEATURES_DIR}/support/world.ts

import { World, setWorldConstructor } from '@cucumber/cucumber';
import { PrismaClient } from '@prisma/client';

export class CustomWorld extends World {
  // 狀態
  lastResponse: Response | null = null;     // When(Command) 寫入、Then 讀取
  queryResult: unknown = null;              // When(Query) 寫入、Then(ReadModel) 讀取
  ids: Map<string, string> = new Map();     // 名稱 → ID 映射
  memo: Map<string, unknown> = new Map();   // 其他臨時狀態

  // 依賴
  prisma!: PrismaClient;                    // Prisma Client
  baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  jwtHelper!: JwtHelper;                    // JWT Token 生成器
}

setWorldConstructor(CustomWorld);
```

---

## cucumber-js 參數語法

```typescript
// 字串參數：使用 {string}，Gherkin 中用引號
When(
  '用戶 {string} 建立網站，名稱為 {string}，產業為 {string}',
  async function (this: CustomWorld, userName: string, siteName: string, industry: string) {
    // userName, siteName, industry: string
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
Given('系統中有以下用戶：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes(); // Array<Record<string, string>>
  for (const row of rows) {
    const userId = row['userId'];
    const name = row['name'];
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

## 常見 Step Definition 範例（User-Actor E2E 版本）

### Aggregate Given（建立前置資料 - 寫入 DB）

```typescript
// ${STEP_DEFINITIONS_DIR}/aggregate-given/user.ts

import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('系統中有以下用戶：', async function (this: CustomWorld, table: DataTable) {
  /**
   * TODO: [事件風暴部位: Aggregate - User]
   * TODO: 參考 Aggregate-Given-Handler.md 實作
   * TODO: 使用 Prisma 寫入 PostgreSQL
   */
});
```

### Command（執行 HTTP API — POST/PUT/DELETE）

```typescript
// ${STEP_DEFINITIONS_DIR}/commands/create-website.ts

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶 {string} 建立網站，名稱為 {string}', async function (this: CustomWorld, userName: string, siteName: string) {
  /**
   * TODO: [事件風暴部位: Command - CreateWebsite]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP POST API，使用 JWT Token
   */
});
```

### Query（執行 HTTP GET API）

```typescript
// ${STEP_DEFINITIONS_DIR}/query/get-website-list.ts

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶 {string} 查詢網站列表', async function (this: CustomWorld, userName: string) {
  /**
   * TODO: [事件風暴部位: Query - GetWebsiteList]
   * TODO: 參考 Query-Handler.md 實作
   * TODO: 調用 HTTP GET API
   */
});
```

### Success/Failure（驗證 HTTP Status Code）

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/success.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then('操作成功', async function (this: CustomWorld) {
  /**
   * TODO: 參考 Success-Failure-Handler.md 實作
   * TODO: 驗證 this.lastResponse.status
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
   */
});
```

### ReadModel Then（驗證 HTTP Response）

```typescript
// ${STEP_DEFINITIONS_DIR}/readmodel-then/website-list.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then('查詢結果應包含 {int} 個網站', async function (this: CustomWorld, count: number) {
  /**
   * TODO: [事件風暴部位: Read Model]
   * TODO: 參考 ReadModel-Then-Handler.md 實作
   * TODO: 驗證 this.lastResponse.json()
   */
});
```

---

## Handler Prompt 映射表

| 事件風暴部位 | Handler Prompt | HTTP 操作 |
|------------|---------------|-----------|
| Aggregate (前置) | Aggregate-Given-Handler.md | Prisma 寫入 DB |
| Command | Command-Handler.md | fetch POST/PUT/DELETE |
| Query | Query-Handler.md | fetch GET |
| Success/Failure | Success-Failure-Handler.md | 驗證 status code |
| Aggregate (後置) | Aggregate-Then-Handler.md | Prisma 查詢 DB |
| Read Model | ReadModel-Then-Handler.md | 驗證 response body |

---

## 目錄結構

```
${STEP_DEFINITIONS_DIR}/
  aggregate-given/
    user.ts
    website.ts
  commands/
    create-website.ts
    delete-website.ts
  query/
    get-website-list.ts
    get-website-detail.ts
  aggregate-then/
    website-status.ts
  readmodel-then/
    website-list.ts
  common-then/
    success.ts
    failure.ts
```

## Step Definition 自動載入

cucumber-js 透過 `cucumber.js` 設定檔的 `require` 自動載入所有 `.ts` 檔案，
不需要手動匯入。

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
