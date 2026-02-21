# User-Actor: Cucumber-js + Next.js 慣例

> 此技術棧使用 Cucumber-js 測試 Next.js API Routes（`app/api/`）。
> 透過 HTTP 呼叫（fetch / supertest）驗證 API 端點行為，無需瀏覽器。

## BDD 框架

- **測試框架**：Cucumber-js (`@cucumber/cucumber`)
- **語言**：TypeScript
- **HTTP 客戶端**：fetch 或 supertest
- **ORM**：Prisma

## 目錄結構

```
specs/
├── features/
│   ├── api-endpoint/           ← User-Actor Feature 檔案
│   │   ├── posts/
│   │   ├── pages/
│   │   └── users/
│   ├── steps/                  ← Step Definitions（所有 Actor 共用）
│   │   ├── commands/           ← When 步驟（HTTP 呼叫）
│   │   ├── query/              ← When 步驟（GET 查詢）
│   │   ├── aggregate_given/    ← Given 步驟（前置條件）
│   │   └── aggregate_then/     ← Then 步驟（驗證結果）
│   └── support/
│       ├── world.ts            ← Cucumber World（共用）
│       └── globalSetup.ts      ← 全域初始化（Prisma seed 等）
└── cucumber.js                 ← Cucumber 設定檔
```

## Step Definition 慣例

```typescript
import { When, Then } from '@cucumber/cucumber';
import type { CustomWorld } from '../support/world';

When('用戶發送 POST 到 {string}', async function(this: CustomWorld, endpoint: string) {
  this.response = await fetch(`${this.baseUrl}${endpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...this.authHeaders },
    body: JSON.stringify(this.requestBody),
  });
});

Then('回應狀態碼應為 {int}', async function(this: CustomWorld, statusCode: number) {
  expect(this.response.status).toBe(statusCode);
});
```

## 測試指令

```bash
# 執行所有測試
npx cucumber-js specs/features/ --tags "not @ignore"
```
