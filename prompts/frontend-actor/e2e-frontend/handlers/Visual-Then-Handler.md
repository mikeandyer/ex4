# Visual-Then-Handler（前端 Then 步驟 — 視覺驗證）

## 觸發條件

Then 語句中驗證頁面上可見的內容，包含：
- 文字可見（`頁面應顯示 "..."`）
- 元素可見/不可見（`「...」應可見`、`「...」應不可見`）
- 列表/表格資料（`頁面應顯示以下{resource}：` + datatable）
- 載入狀態（`應顯示載入狀態`）
- 空狀態（`應顯示空狀態提示`）
- 欄位錯誤（`「{field}」應顯示錯誤 "..."`）
- 按鈕狀態（`「{button}」應為 "..."`）

## 任務

使用 Playwright 的 `expect` 斷言驗證頁面上用戶可見的內容。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `頁面應顯示 "{text}"` | Text | 驗證文字可見 |
| `「{element}」應可見` | Visible | 驗證元素可見 |
| `「{element}」應不可見` | Hidden | 驗證元素不可見 |
| `頁面應顯示以下{resource}：` + datatable | List | 驗證列表/表格資料 |
| `應顯示載入狀態` | Loading | 驗證 loading 呈現 |
| `應顯示空狀態提示` | Empty | 驗證空狀態呈現 |
| `「{field}」應顯示錯誤 "{message}"` | Field Error | 驗證欄位錯誤訊息 |
| `「{button}」應為 "{state}"` | Button State | 驗證按鈕狀態 |

---

## 實作模式

### 驗證文字可見

```typescript
Then('頁面應顯示 "{string}"', async ({ page }, text: string) => {
  await expect(page.getByText(text)).toBeVisible();
});
```

### 驗證元素可見

```typescript
Then('「{string}」應可見', async ({ page }, elementName: string) => {
  // 使用多種 locator 策略嘗試定位
  const element = page.getByRole('heading', { name: elementName })
    .or(page.getByRole('button', { name: elementName }))
    .or(page.getByText(elementName));

  await expect(element).toBeVisible();
});
```

### 驗證元素不可見

```typescript
Then('「{string}」應不可見', async ({ page }, elementName: string) => {
  const element = page.getByText(elementName);
  await expect(element).not.toBeVisible();
});
```

### 驗證列表/表格資料（Datatable）

```typescript
Then('頁面應顯示以下網站：', async ({ page }, dataTable) => {
  const expectedRows = dataTable.hashes();

  for (const row of expectedRows) {
    // 驗證每一行的每個欄位值在頁面上可見
    for (const [_field, value] of Object.entries(row)) {
      await expect(page.getByText(value as string)).toBeVisible();
    }
  }
});
```

### 驗證載入狀態

```typescript
Then('應顯示載入狀態', async ({ page }) => {
  // 常見的 loading 元素
  const loading = page.getByRole('progressbar')
    .or(page.getByText(/載入中|Loading/));

  await expect(loading).toBeVisible();
});
```

### 驗證空狀態

```typescript
Then('應顯示空狀態提示', async ({ page }) => {
  // 空狀態通常有特定的提示文字
  const emptyState = page.getByText(/沒有資料|尚無|No data|Empty/);
  await expect(emptyState).toBeVisible();
});
```

### 驗證欄位錯誤

```typescript
Then('「{string}」應顯示錯誤 "{string}"', async ({ page }, fieldName: string, errorMessage: string) => {
  // 方式 1: 使用 aria-describedby 關聯的錯誤訊息
  const field = page.getByLabel(fieldName);
  const errorId = await field.getAttribute('aria-describedby');
  if (errorId) {
    const error = page.locator(`#${errorId}`);
    await expect(error).toHaveText(errorMessage);
  } else {
    // 方式 2: 在欄位附近找錯誤訊息
    await expect(page.getByText(errorMessage)).toBeVisible();
  }
});
```

### 驗證按鈕狀態

```typescript
Then('「{string}」應為 "{string}"', async ({ page }, buttonName: string, state: string) => {
  const button = page.getByRole('button', { name: buttonName });

  switch (state) {
    case '停用':
    case 'disabled':
      await expect(button).toBeDisabled();
      break;
    case '啟用':
    case 'enabled':
      await expect(button).toBeEnabled();
      break;
    default:
      throw new Error(`未知的按鈕狀態: ${state}`);
  }
});
```

---

## Datatable 驗證策略

### 欄位名使用 api.yml 的 response schema 欄位名

Datatable 的 column header 使用 api.yml response 的欄位名（與 Given 的 API Mock datatable 一致）。

```gherkin
# Given 中 mock 的資料
Given API 回傳以下網站：
  | id    | name    | status       |
  | web-1 | My Blog | PROVISIONING |

# Then 中驗證頁面顯示
Then 頁面應顯示以下網站：
  | name    | status       |
  | My Blog | PROVISIONING |
```

### 只驗證 Gherkin 提到的欄位

Then datatable 的欄位可以比 Given datatable 少，只驗證 Gherkin 提到的欄位。

---

## Critical Rules

### R1: 使用 Playwright `expect` 斷言
所有驗證必須使用 `expect` API，利用其內建的 auto-waiting 和 retry 機制。

```typescript
// ✅ 正確：使用 expect（有 auto-waiting）
await expect(page.getByText('My Blog')).toBeVisible();

// ❌ 錯誤：使用 assert（沒有 retry）
const text = await page.getByText('My Blog').textContent();
assert(text !== null);
```

### R2: 使用語意化 Locator
優先使用 `getByRole`, `getByLabel`, `getByText`，避免 CSS selector。

### R3: 只驗證 Gherkin 提到的內容
只驗證 Gherkin 語句中明確要求的文字/元素，不驗證額外的內容。

```typescript
// Gherkin: Then 頁面應顯示 "My Blog"

// ✅ 正確：只驗證 "My Blog"
await expect(page.getByText('My Blog')).toBeVisible();

// ❌ 錯誤：驗證額外的內容
await expect(page.getByText('My Blog')).toBeVisible();
await expect(page.getByText('Created at')).toBeVisible(); // Gherkin 沒提到
```

### R4: Datatable 驗證逐行檢查
驗證 datatable 時，逐行驗證每個欄位值在頁面上可見。

### R5: 不在 Visual-Then 中驗證 URL 或狀態
URL 驗證使用 State-Then-Handler，toast/redirect 驗證使用 Result-Handler。

### R6: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範。
