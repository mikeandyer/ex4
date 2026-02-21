# 01 Step Definition Template — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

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

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('用戶 "{string}" 已登入', async function (this: CustomWorld, userName: string) {
  // TODO: [事件風暴部位: Page Setup - Auth State]
  // TODO: 參考 Page-Setup-Handler.md 實作
});
```

## 常見 Step Definition 範例

### Page Setup Given（設定頁面狀態 - Auth）

```typescript
// ${STEP_DEFINITIONS_DIR}/page_setup/user_authenticated.ts

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('用戶 "{string}" 已登入', async function (this: CustomWorld, userName: string) {
  // TODO: [事件風暴部位: Page Setup - Auth]
  // TODO: 參考 Page-Setup-Handler.md 實作
  // TODO: 設定 localStorage auth token
});
```

### Page Setup Given（Mock API 回應）

```typescript
// ${STEP_DEFINITIONS_DIR}/page_setup/mock_api_websites.ts

import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('API 回傳以下網站：', async function (this: CustomWorld, dataTable: DataTable) {
  // TODO: [事件風暴部位: Page Setup - API Mock]
  // TODO: 參考 Page-Setup-Handler.md 實作
  // TODO: 使用 this.page.route() mock GET /v1/websites
});
```

### Action When（用戶操作）

```typescript
// ${STEP_DEFINITIONS_DIR}/actions/fill_form.ts

import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶填入以下資料：', async function (this: CustomWorld, dataTable: DataTable) {
  // TODO: [事件風暴部位: User Interaction - Form Fill]
  // TODO: 參考 Action-Handler.md 實作
  // TODO: 逐欄位 locator.fill()
});
```

### Navigation When（頁面導航）

```typescript
// ${STEP_DEFINITIONS_DIR}/navigation/navigate_to_page.ts

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶前往「{string}」頁面', async function (this: CustomWorld, pageName: string) {
  // TODO: [事件風暴部位: Navigation]
  // TODO: 參考 Navigation-Handler.md 實作
  // TODO: 使用 sitemap.yml 查找路由，this.page.goto()
});
```

### Visual Then（驗證可見內容）

```typescript
// ${STEP_DEFINITIONS_DIR}/visual_then/text_visible.ts

import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('頁面應顯示 "{string}"', async function (this: CustomWorld, text: string) {
  // TODO: [事件風暴部位: Visual Assertion]
  // TODO: 參考 Visual-Then-Handler.md 實作
  // TODO: expect(this.page.getByText(text)).toBeVisible()
});
```

### Result Then（驗證操作結果）

```typescript
// ${STEP_DEFINITIONS_DIR}/result_then/toast_visible.ts

import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('應顯示提示 "{string}"', async function (this: CustomWorld, message: string) {
  // TODO: [事件風暴部位: Result - Toast]
  // TODO: 參考 Result-Handler.md 實作
  // TODO: expect(this.page.getByRole('alert')).toHaveText(message)
});
```

### State Then（驗證 URL/狀態）

```typescript
// ${STEP_DEFINITIONS_DIR}/state_then/url_should_be.ts

import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('URL 應為 "{string}"', async function (this: CustomWorld, path: string) {
  // TODO: [事件風暴部位: State - URL]
  // TODO: 參考 State-Then-Handler.md 實作
  // TODO: expect(this.page).toHaveURL(path)
});
```

## Handler Prompt 映射表（含 Playwright 操作）

| 事件風暴部位 | Handler Prompt | Playwright 操作 |
|------------|---------------|----------------|
| Page Setup (Auth) | Page-Setup-Handler.md | localStorage / cookie |
| Page Setup (Navigation) | Page-Setup-Handler.md | this.page.goto() |
| Page Setup (API Mock) | Page-Setup-Handler.md | this.page.route() |
| User Action | Action-Handler.md | click / fill / selectOption |
| Navigation | Navigation-Handler.md | this.page.goto() |
| Visual Assertion | Visual-Then-Handler.md | expect(locator).toBeVisible() |
| Result Assertion | Result-Handler.md | expect(toast/redirect) |
| State Assertion | State-Then-Handler.md | expect(this.page).toHaveURL() |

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

## 函式語法規範

**重要**：必須使用 `function` 關鍵字（非箭頭函式 `=>`），否則 `this` 不會綁定到 World 物件。

```typescript
// ✅ 正確：使用 function 關鍵字
When('...', async function (this: CustomWorld, arg: string) {
  await this.page.click('button');
});

// ❌ 錯誤：箭頭函式（this 不會綁定到 World）
When('...', async (arg: string) => {
  // this 是 undefined!
});
```

## Step Definition 自動載入

cucumber-js 透過 `cucumber.js` 設定檔的 `require` 自動載入所有 `.ts` 檔案，
不需要手動匯入。新增的 Step Definition 檔案會被自動偵測。

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
