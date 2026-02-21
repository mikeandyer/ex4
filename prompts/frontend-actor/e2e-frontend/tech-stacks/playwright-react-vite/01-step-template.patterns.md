# 01 Step Definition Template — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + Playwright + playwright-bdd + React (Vite)

## 掃描現有 Step Definitions

```bash
find ${STEP_DEFINITIONS_DIR} -type f -name "*.ts"
```

## 檢查結果格式

```
✅ 已存在的步驟（不需生成）:
- Given 用戶 "Alice" 已登入
- ...

📝 需要新增的步驟（將生成樣板）:
- When 用戶填入以下資料：
- Then 應顯示提示 "..."
- ...
```

## 樣板輸出格式

```typescript
// ${STEP_DEFINITIONS_DIR}/{分類目錄}/{step檔名}.ts
// 規範：一個 Step Pattern 對應一個 TypeScript module

import { Given } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  // TODO: [事件風暴部位: Page Setup - Auth State]
  // TODO: 參考 Page-Setup-Handler.md 實作
});
```

## 常見 Step Definition 範例

### Page Setup Given（設定頁面狀態 - Auth）

```typescript
// ${STEP_DEFINITIONS_DIR}/page_setup/user_authenticated.ts

import { Given } from '../../../fixtures/base.fixture';

Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  // TODO: [事件風暴部位: Page Setup - Auth]
  // TODO: 參考 Page-Setup-Handler.md 實作
  // TODO: 設定 localStorage auth token
});
```

### Page Setup Given（Mock API 回應）

```typescript
// ${STEP_DEFINITIONS_DIR}/page_setup/mock_api_websites.ts

import { Given } from '../../../fixtures/base.fixture';

Given('API 回傳以下網站：', async ({ page }, dataTable) => {
  // TODO: [事件風暴部位: Page Setup - API Mock]
  // TODO: 參考 Page-Setup-Handler.md 實作
  // TODO: 使用 page.route() mock GET /websites
});
```

### Action When（用戶操作）

```typescript
// ${STEP_DEFINITIONS_DIR}/actions/fill_form.ts

import { When } from '../../../fixtures/base.fixture';

When('用戶填入以下資料：', async ({ page }, dataTable) => {
  // TODO: [事件風暴部位: User Interaction - Form Fill]
  // TODO: 參考 Action-Handler.md 實作
  // TODO: 逐欄位 locator.fill()
});
```

### Navigation When（頁面導航）

```typescript
// ${STEP_DEFINITIONS_DIR}/navigation/navigate_to_page.ts

import { When } from '../../../fixtures/base.fixture';

When('用戶前往「{string}」頁面', async ({ page }, pageName: string) => {
  // TODO: [事件風暴部位: Navigation]
  // TODO: 參考 Navigation-Handler.md 實作
  // TODO: 使用 sitemap.yml 查找路由，page.goto()
});
```

### Visual Then（驗證可見內容）

```typescript
// ${STEP_DEFINITIONS_DIR}/visual_then/text_visible.ts

import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('頁面應顯示 "{string}"', async ({ page }, text: string) => {
  // TODO: [事件風暴部位: Visual Assertion]
  // TODO: 參考 Visual-Then-Handler.md 實作
  // TODO: expect(page.getByText(text)).toBeVisible()
});
```

### Result Then（驗證操作結果）

```typescript
// ${STEP_DEFINITIONS_DIR}/result_then/toast_visible.ts

import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('應顯示提示 "{string}"', async ({ page }, message: string) => {
  // TODO: [事件風暴部位: Result - Toast]
  // TODO: 參考 Result-Handler.md 實作
  // TODO: expect(page.getByRole('alert')).toHaveText(message)
});
```

### State Then（驗證 URL/狀態）

```typescript
// ${STEP_DEFINITIONS_DIR}/state_then/url_should_be.ts

import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('URL 應為 "{string}"', async ({ page }, path: string) => {
  // TODO: [事件風暴部位: State - URL]
  // TODO: 參考 State-Then-Handler.md 實作
  // TODO: expect(page).toHaveURL(path)
});
```

## Handler Prompt 映射表（含 Playwright 操作）

| 事件風暴部位 | Handler Prompt | Playwright 操作 |
|------------|---------------|----------------|
| Page Setup (Auth) | Page-Setup-Handler.md | localStorage / cookie |
| Page Setup (Navigation) | Page-Setup-Handler.md | page.goto() |
| Page Setup (API Mock) | Page-Setup-Handler.md | page.route() |
| User Action | Action-Handler.md | click / fill / selectOption |
| Navigation | Navigation-Handler.md | page.goto() |
| Visual Assertion | Visual-Then-Handler.md | expect(locator).toBeVisible() |
| Result Assertion | Result-Handler.md | expect(toast/redirect) |
| State Assertion | State-Then-Handler.md | expect(page).toHaveURL() |

## 目錄結構

```
${STEP_DEFINITIONS_DIR}/
  page_setup/
    user_authenticated.ts
    mock_api_websites.ts
    mock_api_domains.ts
  actions/
    fill_form.ts
    click_button.ts
  navigation/
    navigate_to_page.ts
  visual_then/
    text_visible.ts
    table_shows_data.ts
  state_then/
    url_should_be.ts
  result_then/
    toast_visible.ts
    redirect_to_page.ts
```

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
