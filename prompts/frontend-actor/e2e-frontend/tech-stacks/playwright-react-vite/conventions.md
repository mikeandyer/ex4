# Conventions: Playwright-BDD + React + Vite

## 語言與檔案格式

- 所有 Step Definition 檔案使用 TypeScript `.ts`
- 所有 React 組件檔案使用 TypeScript `.tsx`
- 所有設定檔使用 TypeScript `.ts`（如 `playwright.config.ts`）

## playwright-bdd 語法

### Import 規則

從 base fixture 檔匯入 Given/When/Then：

```typescript
import { Given } from '../../../fixtures/base.fixture';
import { When } from '../../../fixtures/base.fixture';
import { Then } from '../../../fixtures/base.fixture';
```

- 每個步驟檔只匯入需要的裝飾器（`Given` 或 `When` 或 `Then`）
- 根據目錄深度調整相對路徑

### 函數簽名

使用箭頭函式解構 fixture：

```typescript
// 不需要共享狀態時只解構 page
Given('...', async ({ page }, ...) => {
  // ...
});

// 需要讀寫共享狀態時加入 world
Given('...', async ({ page, world }, ...) => {
  // ...
});
```

### createBdd 設定

在 `base.fixture.ts` 中透過 `createBdd(test)` 匯出裝飾器：

```typescript
import { createBdd } from 'playwright-bdd';
import { test } from './base.fixture';

export const { Given, When, Then } = createBdd(test);
```

## Locator 優先順序

使用 Playwright 語意化 locator，優先順序：

1. `page.getByRole()` — 最優先（語意化、可存取性友好）
2. `page.getByText()` — 驗證可見文字
3. `page.getByLabel()` — 表單欄位
4. `page.getByTestId()` — 當語意化 locator 不適用時使用 `data-testid`
5. `page.locator()` — 最後手段（CSS 選擇器）

## world fixture 物件

`world` 是 `BddWorld` class 的實例，用於跨步驟共享狀態：

- `world.currentUser` — 當前登入用戶
- `world.lastCreatedId` — 最後建立的資源 ID
- `world.strategy` — TestDataStrategy 實例（Mock/Real 切換）

## 測試執行指令

```bash
# BDD 生成 + 執行全部測試
npx bddgen && npx playwright test

# BDD 生成 + 執行特定 feature
npx bddgen && npx playwright test --grep "create-website"

# Real API 模式
USE_REAL_API=1 npx bddgen && npx playwright test
```

## React 組件慣例

### 存根組件（紅燈階段）

```tsx
// src/pages/CreateWebsitePage.tsx
export default function CreateWebsitePage() {
  return <div data-testid="create-website-page">Loading...</div>;
}
```

- 使用 `data-testid` 標記存根
- 只 render 最小 placeholder

### 路由定義

```tsx
// src/App.tsx
import { BrowserRouter, Routes, Route } from 'react-router-dom';

// 路由定義對齊 sitemap.yml
```

## sitemap.yml 作為 SSOT

`sitemap.yml` 是前端路由的 Single Source of Truth：

- `name` — 頁面名稱（Feature File 引用）
- `path` — URL 路由（page.goto() 使用）
- `auth` — 認證需求
- `api_calls` — 關聯的 API endpoints
- `components` — 核心組件清單

## 目錄結構

```
${SPECS_ROOT_DIR}/
  features/
    steps/
      page_setup/       ← Given 步驟
      actions/           ← When 步驟（操作）
      navigation/        ← When 步驟（導航）
      visual_then/       ← Then 步驟（可見內容）
      state_then/        ← Then 步驟（URL/狀態）
      result_then/       ← Then 步驟（操作結果）
  fixtures/
    base.fixture.ts     ← 基礎 fixture（BddWorld, createBdd）
    page-objects/       ← Page Object 定義
    strategies/         ← TestDataStrategy（Mock/Real）
  playwright.config.ts  ← Playwright 設定
```

## 一個 Step 一個 Module

每個 Step Pattern 產出為一個獨立 `.ts` 檔，使用語意化 kebab_case 檔名：

- `user_authenticated.ts`
- `click_button.ts`
- `navigate_to_page.ts`
- `text_visible.ts`
