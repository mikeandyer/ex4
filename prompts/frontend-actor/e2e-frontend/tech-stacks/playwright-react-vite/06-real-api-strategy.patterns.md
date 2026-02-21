# 06 Real API Strategy — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + Playwright + playwright-bdd + React (Vite)

## 實作順序（對應目錄）

```
1. ${FIXTURES_DIR}/strategies/test-data-strategy.ts       ← interface
2. ${FIXTURES_DIR}/strategies/mock-test-data-strategy.ts   ← Mock 實作
3. ${FIXTURES_DIR}/strategies/real-test-data-strategy.ts   ← Real 實作
4. ${FIXTURES_DIR}/base.fixture.ts                         ← Strategy 注入
5. ${STEP_DEFINITIONS_DIR}/page_setup/*.ts                 ← Strategy 委派
6. ${PLAYWRIGHT_CONFIG_PATH}                               ← project 設定
```

## TestDataStrategy Interface

```typescript
// ${FIXTURES_DIR}/strategies/test-data-strategy.ts

export interface TestDataStrategy {
  setupApiResponse(page: Page, resource: string, data: Record<string, string>[]): Promise<void>;
  setupApiError(page: Page, resource: string, statusCode: number): Promise<void>;
  shouldRegisterCatchAll(): boolean;
  cleanup(): Promise<void>;
}
```

## MockTestDataStrategy

```typescript
// ${FIXTURES_DIR}/strategies/mock-test-data-strategy.ts

import { Page } from '@playwright/test';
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
// ${FIXTURES_DIR}/strategies/real-test-data-strategy.ts

import { Page } from '@playwright/test';
import { TestDataStrategy } from './test-data-strategy';

export class RealTestDataStrategy implements TestDataStrategy {
  private backendUrl: string;

  constructor(backendUrl: string = 'http://localhost:8000') {
    this.backendUrl = backendUrl;
  }

  async setupApiResponse(page: Page, resource: string, data: Record<string, string>[]): Promise<void> {
    // 呼叫真實後端 API 建立測試資料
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

## base.fixture.ts 修改

### 修改前

```typescript
export const test = base.extend<{ world: BddWorld }>({
  world: async ({ page }, use) => {
    await page.route('**/v1/**', () => new Promise(() => {}));  // catch-all
    const world = new BddWorld(page);
    await use(world);
  },
});
```

### 修改後

```typescript
import { MockTestDataStrategy } from './strategies/mock-test-data-strategy';
import { RealTestDataStrategy } from './strategies/real-test-data-strategy';
import { TestDataStrategy } from './strategies/test-data-strategy';

export const test = base.extend<{ world: BddWorld }>({
  world: async ({ page }, use) => {
    const strategy = createStrategy();

    if (strategy.shouldRegisterCatchAll()) {
      await page.route('**/v1/**', () => new Promise(() => {}));
    }

    const world = new BddWorld(page, strategy);
    await use(world);

    await strategy.cleanup();  // after each scenario
  },
});

function createStrategy(): TestDataStrategy {
  if (process.env.USE_REAL_API === '1') {
    return new RealTestDataStrategy(/* config from decision file */);
  }
  return new MockTestDataStrategy();
}
```

## Step Definition 修改

### 修改前（Mode 1 only）

```typescript
// mock_api_response.ts
Given(/^API 回傳以下(.+)：$/, async ({ page, world }, resource, dataTable) => {
  const rows = dataTable.hashes();
  switch (resource.trim()) {
    case '網站列表':
      await page.route('**/v1/websites', (route) => { ... });
      break;
    // ...
  }
});
```

### 修改後（Strategy Pattern）

```typescript
// mock_api_response.ts
Given(/^API 回傳以下(.+)：$/, async ({ page, world }, resource, dataTable) => {
  const rows = dataTable.hashes();
  await world.strategy.setupApiResponse(page, resource.trim(), rows);
});
```

## playwright.config.ts 修改（project 區分）

```typescript
// ${PLAYWRIGHT_CONFIG_PATH}
import { defineConfig } from '@playwright/test';

export default defineConfig({
  projects: [
    {
      name: 'mock',
      use: {
        // 預設 Mock 模式（不設定 USE_REAL_API）
      },
    },
    {
      name: 'real',
      use: {
        // Real API 模式
      },
      grep: /@mock-only/,
      grepInvert: true, // 排除 @mock-only 場景
    },
  ],
});
```

## 測試執行指令

```bash
# Mock 模式（回歸）
cd ${SPECS_ROOT_DIR} && npx bddgen && npx playwright test

# Real API 模式（需要先啟動後端）
# Terminal 1:
SERVER_MODE=uvicorn USE_REAL_ADAPTERS=1 behave specs/features/ --no-capture

# Terminal 2:
cd ${SPECS_ROOT_DIR} && USE_REAL_API=1 npx bddgen && npx playwright test

# 特定 feature（Real API 快速迭代）
cd ${SPECS_ROOT_DIR} && USE_REAL_API=1 npx bddgen && npx playwright test --grep "list-domains"
```

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
**文件建立日期**：2026-02-18
**文件版本**：Frontend-Actor E2E Playwright-BDD Version 1.0
**設計模式**：Strategy Pattern（Mock ↔ Real API 切換）+ Decision-Driven Implementation
