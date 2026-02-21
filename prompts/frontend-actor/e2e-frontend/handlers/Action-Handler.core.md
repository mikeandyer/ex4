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

**重要**：
- Action Handler 只執行操作，不驗證結果。驗證由 Then 步驟負責。
- 每個 When 步驟開頭必須呼叫 `world.ensureNavigated()`，觸發 deferred navigation。
- 這些步驟在 Mock 模式和 Real 模式下行為完全一致（操作 UI，不涉及 API 設定）。

---

## Deferred Navigation

Given 步驟只設定 `world.targetPath`，不立即導航。
When 步驟是第一個觸發實際導航的時機。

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

## Locator 優先順序

遵循 Playwright 最佳實踐：
1. Role locator（button / link）— 按鈕、連結
2. Label locator — 表單欄位
3. Text locator（exact match）— 其他可點擊元素

---

## Datatable 欄位名對應

Datatable 的欄位名是中文 UI label，Step Definition 使用 label locator 定位。

```gherkin
When 用戶填入以下資料：
  | 網站名稱 | 說明            | 產業            |
  | My Blog  | A cozy blog     | Food & Beverage |
```

- "網站名稱" → 定位 label "網站名稱"，填入 "My Blog"
- "說明" → 定位 label "說明"，填入 "A cozy blog"
- "產業" → 定位 label "產業"，填入 "Food & Beverage" 或 selectOption

---

## 等待策略

### 操作後不主動等待

Action Handler 只負責操作，不等待操作結果。等待由後續的 Then 步驟中的 Playwright auto-waiting 機制處理。

---

## Critical Rules

### R1: 每個 When 步驟必須呼叫 `world.ensureNavigated()`
確保 deferred navigation 在操作前完成。

### R2: Action 不驗證結果
在 Action Handler 中只執行操作，不驗證結果。驗證由 Then 步驟負責。

### R3: 使用語意化 Locator
優先使用 role locator、label locator、text locator，避免 CSS selector。

### R4: Datatable 欄位名是 UI Label
Datatable 的 column header 使用中文 UI label（與用戶在畫面上看到的一致），而非 API 的欄位名。

### R5: 空值欄位不操作
Datatable 中空值的欄位代表「不填入」，Step Definition 應跳過。

### R6: 使用 `fill()` 而非 `type()`
`fill()` 會清除欄位後填入，行為更可預測。

### R7: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `When`。

### R8: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/action.patterns.md` for TypeScript/Playwright implementation patterns.
