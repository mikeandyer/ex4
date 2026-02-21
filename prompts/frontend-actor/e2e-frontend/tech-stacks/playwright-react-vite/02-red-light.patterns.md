# 02 Red Light — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + Playwright + playwright-bdd + React (Vite)

## 測試執行指令

```bash
$ npx bddgen && npx playwright test
```

## 預期紅燈輸出

```bash
$ npx bddgen && npx playwright test

  ✗ create-website.feature:15 — 成功建立網站 (timeout)
    Error: locator.click: Timeout 30000ms exceeded.
    Waiting for locator('[data-testid="submit-button"]')

    Expected: visible
    Received: not found
```

## React 組件存根（紅燈階段）

### Pages 存根

```tsx
// ${SRC_DIR}/pages/CreateWebsitePage.tsx
export default function CreateWebsitePage() {
  return <div data-testid="create-website-page">Loading...</div>;
}
```

### Components 存根

```tsx
// ${SRC_DIR}/components/CreateWebsiteForm.tsx
export default function CreateWebsiteForm() {
  return <div data-testid="create-website-form">Loading...</div>;
}
```

### Router 設定

```tsx
// ${SRC_DIR}/App.tsx
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import CreateWebsitePage from './pages/CreateWebsitePage';
// 路由定義對齊 ${SITEMAP_SPECS_PATH}

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/websites/new" element={<CreateWebsitePage />} />
        {/* 其他路由... */}
      </Routes>
    </BrowserRouter>
  );
}

export default App;
```

## page.route() Mock API

```typescript
// Step Definition 中使用 page.route() mock API
Given('API 回傳以下網站：', async ({ page }, dataTable) => {
  const rows = dataTable.hashes();
  await page.route('**/v1/websites', (route) => {
    route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(rows),
    });
  });
});
```

## catch-all route（未 mock 的 API 永不回應）

```typescript
// base.fixture.ts 中的 catch-all
await page.route('**/v1/**', () => new Promise(() => {}));
```

## 基礎設施目錄結構

```
${SPECS_ROOT_DIR}/
  fixtures/
    base.fixture.ts          ← BddWorld + createBdd + catch-all route
    page-objects/
      create-website.page.ts ← Page Object locator 定義
  features/
    steps/
      page_setup/
        user_authenticated.ts
        mock_api_websites.ts
      actions/
        fill_form.ts
      visual_then/
        text_visible.ts

${SRC_DIR}/
  App.tsx                    ← 路由定義（對齊 sitemap.yml）
  pages/
    CreateWebsitePage.tsx    ← 存根（data-testid placeholder）
  components/
    CreateWebsiteForm.tsx    ← 存根（data-testid placeholder）
```

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
