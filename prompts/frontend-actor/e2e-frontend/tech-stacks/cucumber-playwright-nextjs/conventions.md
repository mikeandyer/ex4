# Frontend-Actor: Cucumber-js + Playwright + Next.js 慣例

> 此技術棧使用 Cucumber-js 作為 BDD 框架，Playwright 作為瀏覽器驅動。
> 測試 Next.js 前端 UI（Admin Dashboard、Block Editor、Theme 渲染）。

## BDD 框架

- **測試框架**：Cucumber-js (`@cucumber/cucumber`)
- **瀏覽器驅動**：Playwright (`playwright`)
- **語言**：TypeScript
- **前端框架**：Next.js App Router

## 目錄結構

```
specs/
├── features/
│   ├── frontend/                ← Frontend-Actor Feature 檔案
│   │   ├── posts/
│   │   ├── dashboard/
│   │   └── editor/
│   ├── steps/                   ← Step Definitions（所有 Actor 共用）
│   │   ├── navigation/          ← 頁面導航步驟
│   │   ├── action/              ← UI 操作步驟（點擊、填寫）
│   │   ├── visual_then/         ← 視覺驗證步驟
│   │   └── state_then/          ← 狀態驗證步驟
│   ├── support/
│   │   ├── world.ts             ← Cucumber World（含 Playwright page）
│   │   └── hooks.ts             ← Before/After hooks（啟動/關閉瀏覽器）
│   └── fixtures/
│       └── page-objects/        ← Page Object 模式
└── cucumber.js                  ← Cucumber 設定檔
└── playwright.config.ts         ← Playwright 設定（viewport、baseURL 等）
```

## World 物件（含 Playwright）

```typescript
import { World, setWorldConstructor } from '@cucumber/cucumber';
import { Browser, Page, chromium } from 'playwright';

export class CustomWorld extends World {
  browser!: Browser;
  page!: Page;
  baseUrl = 'http://localhost:3000';
}

setWorldConstructor(CustomWorld);
```

## Hooks（瀏覽器生命週期）

```typescript
import { Before, After, BeforeAll, AfterAll } from '@cucumber/cucumber';

BeforeAll(async function() {
  // 啟動瀏覽器（per-session）
  this.browser = await chromium.launch();
});

Before(async function(this: CustomWorld) {
  // 每個 Scenario 建立新頁面
  this.page = await this.browser.newPage();
});

After(async function(this: CustomWorld) {
  await this.page.close();
});

AfterAll(async function() {
  await this.browser.close();
});
```

## Step Definition 慣例

```typescript
import { When, Then } from '@cucumber/cucumber';
import type { CustomWorld } from '../support/world';

When('用戶點擊「{string}」按鈕', async function(this: CustomWorld, buttonText: string) {
  await this.page.getByRole('button', { name: buttonText }).click();
});

Then('頁面應顯示 {string}', async function(this: CustomWorld, text: string) {
  await expect(this.page.getByText(text)).toBeVisible();
});
```

## 測試指令

```bash
# 執行前端測試（需先啟動 Next.js dev server）
npx cucumber-js specs/features/ --tags "not @ignore"

# Real API 模式
USE_REAL_API=1 npx cucumber-js specs/features/ --tags "not @ignore"
```
