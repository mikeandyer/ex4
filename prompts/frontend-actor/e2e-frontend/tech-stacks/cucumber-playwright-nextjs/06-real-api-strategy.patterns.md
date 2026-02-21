# 06 Real API Strategy — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

## 實作順序（對應目錄）

```
1. ${HELPERS_DIR}/test-data-strategy.ts             ← interface
2. ${HELPERS_DIR}/mock-test-data-strategy.ts         ← Mock 實作
3. ${HELPERS_DIR}/real-test-data-strategy.ts         ← Real 實作
4. ${ALL_FEATURES_DIR}/support/world.ts              ← Strategy 掛載到 World
5. ${ALL_FEATURES_DIR}/support/hooks.ts              ← Strategy 初始化
6. ${STEP_DEFINITIONS_DIR}/page_setup/*.ts           ← Strategy 委派
```

## TestDataStrategy Interface

```typescript
// ${HELPERS_DIR}/test-data-strategy.ts

import { Page } from 'playwright';

export interface TestDataStrategy {
  setupApiResponse(page: Page, resource: string, data: Record<string, string>[]): Promise<void>;
  setupApiError(page: Page, resource: string, statusCode: number): Promise<void>;
  shouldRegisterCatchAll(): boolean;
  cleanup(): Promise<void>;
}
```

## MockTestDataStrategy

```typescript
// ${HELPERS_DIR}/mock-test-data-strategy.ts

import { Page } from 'playwright';
import { TestDataStrategy } from './test-data-strategy';

export class MockTestDataStrategy implements TestDataStrategy {
  async setupApiResponse(page: Page, resource: string, data: Record<string, string>[]): Promise<void> {
    switch (resource) {
      case '網站列表':
        await page.route('**/v1/websites', (route) => {
          route.fulfill({
            status: 200,
            contentType: 'application/json',
            body: JSON.stringify(data),
          });
        });
        break;
      // ... 其他 resource
    }
  }

  async setupApiError(page: Page, resource: string, statusCode: number): Promise<void> {
    // page.route() 回傳錯誤 status
  }

  shouldRegisterCatchAll(): boolean {
    return true;
  }

  async cleanup(): Promise<void> {
    // 無操作
  }
}
```

## RealTestDataStrategy

```typescript
// ${HELPERS_DIR}/real-test-data-strategy.ts

import { Page } from 'playwright';
import { TestDataStrategy } from './test-data-strategy';

export class RealTestDataStrategy implements TestDataStrategy {
  private backendUrl: string;

  constructor(backendUrl: string = 'http://localhost:3000') {
    this.backendUrl = backendUrl;
  }

  async setupApiResponse(page: Page, resource: string, data: Record<string, string>[]): Promise<void> {
    // 呼叫真實後端 API Routes 建立測試資料
    switch (resource) {
      case '網站列表':
        for (const item of data) {
          await fetch(`${this.backendUrl}/v1/websites`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(item),
          });
        }
        break;
      // ... 其他 resource
    }
  }

  async setupApiError(page: Page, resource: string, statusCode: number): Promise<void> {
    // Real 模式下某些錯誤場景可能不適用
    // 跳過或使用 Fault Injection API
  }

  shouldRegisterCatchAll(): boolean {
    return false;
  }

  async cleanup(): Promise<void> {
    // 呼叫 Reset API 清理
    await fetch(`${this.backendUrl}/v1/test/reset`, { method: 'POST' });
  }
}
```

## hooks.ts 修改

### 修改前

```typescript
Before(async function (this: CustomWorld) {
  this.browser = browser;
  this.context = await browser.newContext();
  this.page = await this.context.newPage();

  // catch-all
  await this.page.route('**/v1/**', () => new Promise(() => {}));
});
```

### 修改後

```typescript
import { MockTestDataStrategy } from '../helpers/mock-test-data-strategy';
import { RealTestDataStrategy } from '../helpers/real-test-data-strategy';
import { TestDataStrategy } from '../helpers/test-data-strategy';

function createStrategy(): TestDataStrategy {
  if (process.env.USE_REAL_API === '1') {
    return new RealTestDataStrategy();
  }
  return new MockTestDataStrategy();
}

Before(async function (this: CustomWorld) {
  this.browser = browser;
  this.context = await browser.newContext();
  this.page = await this.context.newPage();

  // 初始化 Strategy
  this.strategy = createStrategy();

  if (this.strategy.shouldRegisterCatchAll()) {
    await this.page.route('**/v1/**', () => new Promise(() => {}));
  }
});

After(async function (this: CustomWorld) {
  await this.strategy.cleanup();  // 每個 scenario 後清理
  await this.context.close();
});
```

## Step Definition 修改

### 修改前（Mode 1 only）

```typescript
Given(/^API 回傳以下(.+)：$/, async function (this: CustomWorld, resource: string, dataTable: DataTable) {
  const rows = dataTable.hashes();
  switch (resource.trim()) {
    case '網站列表':
      await this.page.route('**/v1/websites', (route) => { ... });
      break;
    // ...
  }
});
```

### 修改後（Strategy Pattern）

```typescript
Given(/^API 回傳以下(.+)：$/, async function (this: CustomWorld, resource: string, dataTable: DataTable) {
  const rows = dataTable.hashes();
  await this.strategy.setupApiResponse(this.page, resource.trim(), rows);
});
```

## 測試執行指令

```bash
# Mock 模式（回歸）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# Real API 模式（需要先啟動 Next.js dev server）
# Terminal 1:
npm run dev

# Terminal 2:
USE_REAL_API=1 npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore and not @mock-only"

# 特定 feature（Real API 快速迭代）
USE_REAL_API=1 npx cucumber-js ${FEATURE_DIR}/list-domains.feature
```

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
**設計模式**：Strategy Pattern（Mock ↔ Real API 切換）+ Decision-Driven Implementation
