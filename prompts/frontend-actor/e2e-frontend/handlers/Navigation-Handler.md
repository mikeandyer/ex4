# Navigation-Handler（前端 When 步驟 — 頁面導航）

## 觸發條件

When 語句中用戶導航到其他頁面：
- `用戶前往「{page}」頁面`

## 任務

使用 Playwright `page.goto()` 導航到指定頁面，路由映射來自 `sitemap.yml`。

**與 Page-Setup-Handler（Given）的差異**：
- **Page-Setup-Handler (Given)**：設定測試的初始頁面狀態
- **Navigation-Handler (When)**：模擬用戶在測試過程中的導航操作

---

## 識別規則

| 句型 | 說明 |
|------|------|
| `用戶前往「{page}」頁面` | 導航到指定頁面 |

---

## 實作模式

### 基本導航

```typescript
When('用戶前往「{string}」頁面', async ({ page }, pageName: string) => {
  // 1. 從 sitemap.yml 查找路由
  const routes: Record<string, string> = {
    '網站列表': '/websites',
    '建立網站': '/websites/new',
    '網站詳情': '/websites/:id',
    '結帳': '/billing/checkout',
  };

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 2. 導航並等待頁面穩定
  await page.goto(path);
  await page.waitForLoadState('networkidle');
});
```

### 帶參數的導航

若頁面路徑包含動態參數（如 `:id`），從 world 中取得：

```typescript
When('用戶前往「{string}」頁面', async ({ page, world }, pageName: string) => {
  const routes: Record<string, string> = {
    '網站詳情': '/websites/:id',
  };

  let path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 替換路徑參數
  if (path.includes(':id') && world.lastCreatedId) {
    path = path.replace(':id', world.lastCreatedId);
  }

  await page.goto(path);
  await page.waitForLoadState('networkidle');
});
```

---

## 與 Page-Setup-Handler 的差異

| 面向 | Page-Setup-Handler (Given) | Navigation-Handler (When) |
|------|---------------------------|--------------------------|
| Gherkin 位置 | Given | When |
| 目的 | 設定初始頁面狀態 | 模擬用戶導航操作 |
| 時機 | 測試開始前（Background） | 測試過程中 |
| 範例 | `Given 用戶在「網站列表」頁面` | `When 用戶前往「建立網站」頁面` |

---

## Critical Rules

### R1: 路由必須對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R2: 導航後等待頁面穩定
`page.goto()` 後使用 `waitForLoadState('networkidle')` 或等待特定元素出現。

```typescript
// ✅ 正確：等待頁面穩定
await page.goto(path);
await page.waitForLoadState('networkidle');

// ❌ 錯誤：不等待
await page.goto(path);
// 後續操作可能因頁面未載入完成而失敗
```

### R3: 不在 Navigation Handler 中驗證結果
導航後的頁面內容驗證由 Then 步驟處理。

```typescript
// ✅ 正確：只導航
await page.goto(path);

// ❌ 錯誤：在 Navigation 中驗證
await page.goto(path);
await expect(page.getByText('建立網站')).toBeVisible(); // 應在 Then 中
```

### R4: 動態參數從 world 取得
路徑中的動態參數（如 `:id`）從 `world` 中取得，不硬編碼。

### R5: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範。
