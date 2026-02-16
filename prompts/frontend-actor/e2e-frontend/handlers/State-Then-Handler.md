# State-Then-Handler（前端 Then 步驟 — 狀態驗證）

## 觸發條件

Then 語句中驗證頁面的非視覺狀態，包含：
- URL 路徑（`URL 應為 "..."`）

## 任務

使用 Playwright 的 `expect(page)` 驗證頁面的狀態（URL、localStorage 等非視覺層面）。

**與 Visual-Then-Handler 的差異**：
- **Visual-Then-Handler**：驗證用戶肉眼可見的內容（文字、元素、列表）
- **State-Then-Handler**：驗證頁面的非視覺狀態（URL、storage、application state）

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `URL 應為 "{path}"` | URL | 驗證當前 URL 路徑 |

---

## 實作模式

### 驗證 URL

```typescript
Then('URL 應為 "{string}"', async ({ page }, path: string) => {
  // 使用 Playwright 內建的 URL 斷言
  await expect(page).toHaveURL(path);
});
```

### 驗證 URL（含動態參數）

若 URL 包含動態 ID，使用正則表達式：

```typescript
Then('URL 應為 "{string}"', async ({ page }, path: string) => {
  if (path.includes(':id')) {
    // 將 :id 轉為正則
    const pattern = new RegExp(path.replace(':id', '[\\w-]+'));
    await expect(page).toHaveURL(pattern);
  } else {
    await expect(page).toHaveURL(path);
  }
});
```

---

## Critical Rules

### R1: 使用 Playwright `expect(page)` 斷言
URL 驗證使用 `expect(page).toHaveURL()`，利用其 auto-waiting 機制。

```typescript
// ✅ 正確：使用 expect（有 auto-waiting）
await expect(page).toHaveURL('/websites/123');

// ❌ 錯誤：直接取 URL 比較（沒有 retry）
const url = page.url();
assert(url === '/websites/123');
```

### R2: URL 路徑對齊 `sitemap.yml`
驗證的 URL 路徑必須與 sitemap.yml 中定義的路由一致。

### R3: 不在 State-Then 中驗證視覺內容
可見文字/元素驗證使用 Visual-Then-Handler。

### R4: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範。
