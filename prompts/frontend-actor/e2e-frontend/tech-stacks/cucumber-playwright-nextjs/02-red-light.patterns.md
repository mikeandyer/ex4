# 02 Red Light — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

## 測試執行指令

```bash
$ npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## 預期紅燈輸出

```bash
$ npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

Feature: 建立網站
  Scenario: 成功建立網站
    Given 用戶 "Alice" 已登入                              ✓
    And 用戶在「建立網站」頁面                               ✓
    When 用戶填入以下資料：                                  ✗ (TimeoutError)
      Error: locator.fill: Timeout 30000ms exceeded.
      Waiting for locator('label:has-text("網站名稱")')

0 scenarios passed, N failed
```

## Next.js App Router 存根（紅燈階段）

### Pages 存根

```tsx
// ${SRC_DIR}/app/websites/new/page.tsx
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

### Next.js App Router 路由

Next.js App Router 使用檔案系統路由，不需要手動配置 Router：

```
${SRC_DIR}/app/
├── layout.tsx                   ← Root Layout
├── page.tsx                     ← 首頁 /
├── websites/
│   ├── page.tsx                 ← /websites（網站列表）
│   ├── new/
│   │   └── page.tsx             ← /websites/new（建立網站）
│   └── [id]/
│       └── page.tsx             ← /websites/:id（網站詳情）
├── domains/
│   ├── page.tsx                 ← /domains（網域列表）
│   ├── new/
│   │   └── page.tsx             ← /domains/new（註冊網域）
│   └── [id]/
│       └── page.tsx             ← /domains/:id（網域詳情）
└── billing/
    ├── page.tsx                 ← /billing（帳務總覽）
    └── pricing/
        └── page.tsx             ← /billing/pricing（方案定價）
```

路由對齊 `${SITEMAP_SPECS_PATH}` 中的 path 定義。

## this.page.route() Mock API

```typescript
// Step Definition 中使用 this.page.route() mock API
Given('API 回傳以下網站：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();
  await this.page.route('**/v1/websites', (route) => {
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
// support/hooks.ts 中的 Before hook
Before(async function (this: CustomWorld) {
  // ... 建立 context + page ...

  // catch-all：未被 mock 的 API 永不回應（確保每個 API 都被顯式 mock）
  await this.page.route('**/v1/**', () => new Promise(() => {}));
});
```

## 基礎設施目錄結構

```
${SPECS_ROOT_DIR}/
  features/
    support/
      world.ts                   ← CustomWorld（含 page、ensureNavigated()）
      hooks.ts                   ← BeforeAll / Before / After / AfterAll + catch-all route
    steps/
      page_setup/
        user_authenticated.ts
        mock_api_websites.ts
      actions/
        fill_form.ts
      visual_then/
        text_visible.ts
    *.feature

${SRC_DIR}/
  app/                           ← Next.js App Router（檔案系統路由）
    websites/
      page.tsx                   ← 存根
      new/
        page.tsx                 ← 存根
    layout.tsx                   ← Root Layout
  components/
    CreateWebsiteForm.tsx        ← 存根（data-testid placeholder）
```

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
