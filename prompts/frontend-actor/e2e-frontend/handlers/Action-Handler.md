# Action-Handler（前端 When 步驟 — 用戶操作）

## 觸發條件

When 語句中用戶直接操作 UI 元素，包含：
- 點擊按鈕/連結（`用戶點擊「...」`）
- 填入單一欄位（`用戶在「...」輸入 "..."`）
- 填入多欄位（`用戶填入以下資料：` + datatable）
- 提交表單（`用戶提交表單`）
- 選擇選項（`用戶選擇「...」`）

## 任務

使用 Playwright locator 操作 UI 元素，模擬用戶的互動行為。

**重要**：Action Handler 只執行操作，不驗證結果。驗證由 Then 步驟（Visual-Then / State-Then / Result）負責。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `用戶點擊「{element}」` | Click | 點擊按鈕或連結 |
| `用戶在「{field}」輸入 "{value}"` | Fill | 填入單一欄位 |
| `用戶填入以下資料：` + datatable | Form Fill | 填入多個欄位 |
| `用戶提交表單` | Submit | 提交表單 |
| `用戶選擇「{option}」` | Select | 選擇下拉選項 |

---

## 實作模式

### 點擊按鈕/連結

```typescript
When('用戶點擊「{string}」', async ({ page }, elementName: string) => {
  // 使用 getByRole 或 getByText 定位元素
  const element = page.getByRole('button', { name: elementName })
    || page.getByRole('link', { name: elementName });

  await element.click();
});
```

**Locator 優先順序**（遵循 Playwright 最佳實踐）：
1. `getByRole('button', { name })` — 按鈕
2. `getByRole('link', { name })` — 連結
3. `getByText(name)` — 其他可點擊元素

### 填入單一欄位

```typescript
When('用戶在「{string}」輸入 "{string}"', async ({ page }, fieldName: string, value: string) => {
  // 使用 getByLabel 定位表單欄位
  const field = page.getByLabel(fieldName);

  await field.fill(value);
});
```

### 填入多欄位（Datatable）

```typescript
When('用戶填入以下資料：', async ({ page }, dataTable) => {
  const data = dataTable.hashes()[0]; // 取第一行資料

  // 逐欄位填入
  for (const [fieldName, value] of Object.entries(data)) {
    if (value === '') continue; // 空值代表不填
    const field = page.getByLabel(fieldName);
    await field.fill(value as string);
  }
});
```

### 提交表單

```typescript
When('用戶提交表單', async ({ page }) => {
  // 方式 1: 點擊提交按鈕
  const submitButton = page.getByRole('button', { name: /提交|送出|建立|確認/ });
  await submitButton.click();
});
```

### 選擇下拉選項

```typescript
When('用戶選擇「{string}」', async ({ page }, optionName: string) => {
  // 使用 selectOption 選擇下拉選項
  // 具體的 locator 取決於元件實作（原生 select 或自定義 dropdown）
  await page.getByRole('combobox').selectOption({ label: optionName });
});
```

---

## Datatable 欄位名對應

Datatable 的欄位名是中文 UI label，Step Definition 使用 `getByLabel()` 定位。

```gherkin
When 用戶填入以下資料：
  | 網站名稱 | 說明            | 產業            |
  | My Blog  | A cozy blog     | Food & Beverage |
```

```typescript
// "網站名稱" → page.getByLabel("網站名稱").fill("My Blog")
// "說明"     → page.getByLabel("說明").fill("A cozy blog")
// "產業"     → page.getByLabel("產業").fill("Food & Beverage") 或 selectOption
```

---

## 等待策略

### 操作後不主動等待

Action Handler 只負責操作，不等待操作結果。等待由後續的 Then 步驟中的 Playwright auto-waiting 機制處理。

```typescript
// ✅ 正確：只操作，不等待結果
await submitButton.click();

// ❌ 錯誤：在 Action 中等待結果
await submitButton.click();
await page.waitForSelector('.success-toast'); // 應該在 Then 中處理
```

### 例外：需要等待 API 回應的操作

若操作觸發頁面導航或 API 請求，可使用 `waitForResponse` 確保操作完成：

```typescript
When('用戶提交表單', async ({ page }) => {
  const submitButton = page.getByRole('button', { name: /提交|送出|建立|確認/ });

  // 等待 API 回應完成
  await Promise.all([
    page.waitForResponse(resp => resp.url().includes('/api/') && resp.status() === 200),
    submitButton.click(),
  ]);
});
```

---

## Critical Rules

### R1: Action 不驗證結果
在 Action Handler 中只執行操作，不驗證結果。驗證由 Then 步驟負責。

```typescript
// ✅ 正確：只操作
await page.getByRole('button', { name: '建立網站' }).click();

// ❌ 錯誤：在 Action 中驗證
await page.getByRole('button', { name: '建立網站' }).click();
await expect(page.getByText('建立成功')).toBeVisible(); // 應在 Then 中
```

### R2: 使用語意化 Locator
優先使用 `getByRole`, `getByLabel`, `getByText`，避免 CSS selector。

```typescript
// ✅ 正確：語意化 locator
page.getByRole('button', { name: '建立網站' });
page.getByLabel('網站名稱');

// ❌ 錯誤：CSS selector
page.locator('.btn-primary');
page.locator('#website-name-input');
```

### R3: Datatable 欄位名是 UI Label
Datatable 的 column header 使用中文 UI label（與用戶在畫面上看到的一致），而非 API 的欄位名。

```gherkin
# ✅ 正確：使用 UI label
| 網站名稱 | 說明        |
| My Blog  | A cozy blog |

# ❌ 錯誤：使用 API 欄位名
| name    | description |
| My Blog | A cozy blog |
```

### R4: 空值欄位不操作
Datatable 中空值的欄位代表「不填入」，Step Definition 應跳過。

### R5: 使用 `fill()` 而非 `type()`
`fill()` 會清除欄位後填入，行為更可預測。

```typescript
// ✅ 正確：使用 fill
await field.fill('My Blog');

// ❌ 錯誤：使用 type（不會清除現有值）
await field.type('My Blog');
```

### R6: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。
