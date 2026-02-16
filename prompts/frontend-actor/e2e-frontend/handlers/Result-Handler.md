# Result-Handler（前端 Then 步驟 — 操作結果驗證）

## 觸發條件

Then 語句中驗證操作的結果回饋，包含：
- Toast 通知（`應顯示提示 "..."`）
- 錯誤訊息（`應顯示錯誤 "..."`）
- 頁面跳轉（`用戶應被導向「...」頁面`）

## 任務

驗證用戶操作後的結果回饋——成功提示、錯誤訊息、或頁面跳轉。

**與其他 Then Handler 的差異**：
- **Visual-Then-Handler**：驗證靜態可見內容（文字、元素、列表）
- **State-Then-Handler**：驗證非視覺狀態（URL、storage）
- **Result-Handler**：驗證操作後的動態回饋（toast、error、redirect）

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `應顯示提示 "{message}"` | Toast (Success) | 驗證成功 toast 通知 |
| `應顯示錯誤 "{message}"` | Error | 驗證錯誤訊息 |
| `用戶應被導向「{page}」頁面` | Redirect | 驗證頁面跳轉 |

---

## 實作模式

### 驗證 Toast 通知

```typescript
Then('應顯示提示 "{string}"', async ({ page }, message: string) => {
  // Toast 通常使用 role="alert" 或 role="status"
  const toast = page.getByRole('alert')
    .or(page.getByRole('status'));

  await expect(toast).toContainText(message);
});
```

### 驗證錯誤訊息

```typescript
Then('應顯示錯誤 "{string}"', async ({ page }, message: string) => {
  // 錯誤訊息可能是 toast、inline error、或 alert
  const error = page.getByRole('alert')
    .or(page.getByText(message));

  await expect(error).toBeVisible();
  await expect(error).toContainText(message);
});
```

### 驗證頁面跳轉

```typescript
Then('用戶應被導向「{string}」頁面', async ({ page }, pageName: string) => {
  // 1. 從 sitemap.yml 查找路由
  const routes: Record<string, string> = {
    '網站列表': '/websites',
    '建立網站': '/websites/new',
    '網站詳情': '/websites/:id',
    '結帳': '/billing/checkout',
  };

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 2. 驗證 URL（支援動態參數）
  if (path.includes(':')) {
    const pattern = new RegExp(path.replace(/:[\w]+/g, '[\\w-]+'));
    await expect(page).toHaveURL(pattern);
  } else {
    await expect(page).toHaveURL(path);
  }
});
```

---

## Toast vs Error 的區別

| 面向 | Toast（成功提示） | Error（錯誤訊息） |
|------|-----------------|-----------------|
| 句型 | `應顯示提示 "..."` | `應顯示錯誤 "..."` |
| 常見 UI | Toast notification | Toast / inline error / alert |
| 語境 | 操作成功後 | 操作失敗後 |
| ARIA role | `role="status"` 或 `role="alert"` | `role="alert"` |

---

## Redirect 驗證注意事項

### 等待導航完成

頁面跳轉可能需要時間，Playwright 的 `expect(page).toHaveURL()` 有內建 auto-waiting，會自動重試直到 URL 匹配。

```typescript
// ✅ 正確：expect 有 auto-waiting
await expect(page).toHaveURL('/websites');

// ❌ 錯誤：直接比較 URL（可能跳轉尚未完成）
const url = page.url();
assert(url.includes('/websites'));
```

### 動態 ID 的路徑

跳轉到詳情頁時，URL 可能包含動態 ID（如 `/websites/abc-123`），使用正則表達式匹配。

---

## Critical Rules

### R1: 使用 Playwright `expect` 斷言
所有驗證必須使用 `expect` API，利用其 auto-waiting 和 retry 機制。

### R2: Toast/Error 使用 ARIA role 定位
優先使用 `getByRole('alert')` 或 `getByRole('status')` 定位通知元素。

```typescript
// ✅ 正確：使用 ARIA role
page.getByRole('alert');

// ❌ 避免：CSS selector
page.locator('.toast-success');
```

### R3: Redirect 路由對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R4: 不在 Result-Handler 中驗證靜態內容
頁面靜態內容（文字、列表）使用 Visual-Then-Handler 驗證。

### R5: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範。
