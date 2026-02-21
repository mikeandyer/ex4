# Step Definition 組織規範 — Playwright-BDD TypeScript Code Patterns

> 對應核心規範：`../../Step-Definition組織規範.core.md`

---

## 目錄結構範例

```
specs-frontend/
├── fixtures/
│   ├── base.fixture.ts        # BddWorld + createBdd
│   ├── page-objects/          # Page Object 定義
│   │   ├── website-list.page.ts
│   │   └── create-website.page.ts
│   └── strategies/            # TestDataStrategy（Mock/Real）
│       ├── test-data-strategy.ts
│       ├── mock-test-data-strategy.ts
│       └── real-test-data-strategy.ts
├── features/
│   ├── steps/
│   │   ├── page_setup/        # Given: 頁面狀態設定
│   │   │   ├── user_authenticated.ts
│   │   │   └── mock_api_response.ts
│   │   ├── actions/           # When: 用戶操作
│   │   │   ├── click_button.ts
│   │   │   └── fill_form.ts
│   │   ├── navigation/        # When: 頁面導航
│   │   │   └── navigate_to_page.ts
│   │   ├── visual_then/       # Then: 驗證可見內容
│   │   │   ├── text_visible.ts
│   │   │   └── table_shows_data.ts
│   │   ├── state_then/        # Then: 驗證 URL/狀態
│   │   │   └── url_should_be.ts
│   │   └── result_then/       # Then: 驗證操作結果
│   │       ├── toast_visible.ts
│   │       └── redirect_to_page.ts
│   └── *.feature              # Feature Files
├── sitemap.yml                # 前端路由 SSOT
└── playwright.config.ts       # Playwright 設定
```

---

## Step Definition 匯入

playwright-bdd 使用 `createBdd(test)` 產生 Given/When/Then，從 `base.fixture.ts` 匯入：

```typescript
// specs-frontend/features/steps/page_setup/user_authenticated.ts
import { Given } from '../../../fixtures/base.fixture';

Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  // ...
});
```

Playwright 自動發現 step definitions，不需要額外的註冊檔案。

---

## 共用邏輯提取

### 路由映射

```typescript
// specs-frontend/features/steps/helpers/routes.ts

export const ROUTES: Record<string, string> = {
  '網站列表': '/websites',
  '建立網站': '/websites/new',
  '網站詳情': '/websites/:id',
  '網域列表': '/domains',
  '註冊網域': '/domains/new',
  '網域詳情': '/domains/:id',
  '方案定價': '/billing/pricing',
  '帳務總覽': '/billing',
};

export function resolveRoute(pageName: string, params?: Record<string, string>): string {
  const path = ROUTES[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  let resolved = path;
  if (params) {
    for (const [key, value] of Object.entries(params)) {
      resolved = resolved.replace(`:${key}`, value);
    }
  }
  return resolved;
}
```

### World 操作

```typescript
// 透過 world fixture 在步驟間共享狀態
// Given 步驟
world.currentUser = userName;
world.authToken = token;

// When 步驟
world.targetPath = path;
await world.ensureNavigated();

// Then 步驟
await world.ensureNavigated();
```
