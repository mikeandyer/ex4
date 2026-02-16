# Page-Setup-Handler（前端 Given 步驟）

## 觸發條件

Given 語句中設定頁面的前置狀態，包含：
- 用戶認證狀態（`用戶 "..." 已登入`）
- 頁面導航（`用戶在「...」頁面`）
- API Mock 回應（`API 回傳以下...`）
- 元素初始狀態（`「...」顯示為 "..."`）

## 任務

設定 Playwright page 的初始狀態，讓後續的 When 步驟可以在正確的頁面環境中操作。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `用戶 "{name}" 已登入` | Auth | 設定認證 token |
| `用戶在「{page}」頁面` | Navigation | 導航到指定頁面 |
| `API 回傳以下{resource}：` + datatable | API Mock (Success) | Mock 成功回應 |
| `API 回傳錯誤 {code}` | API Mock (Error) | Mock 錯誤回應 |
| `「{element}」顯示為 "{state}"` | Element State | 設定元素初始狀態 |

---

## 實作模式

### Auth 設定

```typescript
Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  // 1. 創建 mock JWT token
  const token = `mock-jwt-token-for-${userName}`;

  // 2. 設定 auth state（在頁面載入前）
  await page.addInitScript((t) => {
    localStorage.setItem('auth_token', t);
  }, token);

  // 3. 儲存用戶資訊到 world（供後續步驟使用）
  world.currentUser = userName;
});
```

### 頁面導航

```typescript
Given('用戶在「{string}」頁面', async ({ page }, pageName: string) => {
  // 1. 從 sitemap.yml 查找路由（或使用硬編碼映射）
  const routes: Record<string, string> = {
    '網站列表': '/websites',
    '建立網站': '/websites/new',
    '網站詳情': '/websites/:id',
    '結帳': '/billing/checkout',
  };

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 2. 導航
  await page.goto(path);
  await page.waitForLoadState('networkidle');
});
```

### API Mock（成功回應）

```typescript
Given('API 回傳以下網站：', async ({ page }, dataTable) => {
  const websites = dataTable.hashes();

  // 1. Mock API endpoint（URL 必須對齊 api.yml）
  await page.route('**/api/v1/websites', (route) => {
    route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        success: true,
        data: { items: websites, total: websites.length },
      }),
    });
  });
});
```

### API Mock（錯誤回應）

```typescript
Given('API 回傳錯誤 {int}', async ({ page }, statusCode: number) => {
  // Mock 所有 API 呼叫回傳錯誤
  await page.route('**/api/v1/**', (route) => {
    route.fulfill({
      status: statusCode,
      contentType: 'application/json',
      body: JSON.stringify({
        success: false,
        error: { code: 'SERVER_ERROR', message: 'Internal Server Error' },
      }),
    });
  });
});
```

---

## Critical Rules

### R1: API mock URL 必須對齊 `api.yml`
`page.route()` 的 URL pattern 必須與 api.yml 的 endpoint paths 一致。

### R2: Mock response 結構必須對齊 `api.yml`
JSON response 的結構必須與 api.yml 的 response schema 一致（欄位名、型別、嵌套結構）。

### R3: Auth 設定必須在頁面載入前
使用 `page.addInitScript()` 或在 `page.goto()` 前設定 localStorage，確保頁面載入時 auth state 已就緒。

### R4: 導航後等待頁面穩定
`page.goto()` 後使用 `waitForLoadState('networkidle')` 或等待特定元素出現。

### R5: 頁面路由對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R6: Datatable 欄位名使用 api.yml 的 response schema 欄位名
確保 Feature File datatable 與 api.yml response 欄位一致，Step Definition 中直接使用。
