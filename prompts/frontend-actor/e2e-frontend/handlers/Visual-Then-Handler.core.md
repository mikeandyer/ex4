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

使用斷言驗證頁面上用戶可見的內容。

**重要**：
- 每個 Then 步驟開頭必須呼叫 `world.ensureNavigated()`，觸發 deferred navigation。
- 這些步驟在 Mock 模式和 Real 模式下行為完全一致（驗證 UI，不涉及 API 設定）。

---

## Deferred Navigation

Given 步驟只設定 `world.targetPath`，不立即導航。
Then 步驟（如果是場景中第一個觸發的步驟）也會觸發導航。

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

## 元素映射概念

對於非文字名稱的元素（如進度條、對話框），使用元素映射表將中文名稱對應到特定 ARIA role：
- `進度條` → `progressbar` role
- `確認對話框` → `dialog` role
- 其他 → 依序嘗試 heading / button / text

新增特殊元素時，在映射表中添加即可。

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

### 使用 `.first()` 避免多重匹配

驗證 datatable 值時使用 `.first()` 避免頁面上有多個相同文字的匹配錯誤。

---

## 欄位錯誤驗證概念

欄位錯誤驗證依賴 `aria-describedby` 屬性關聯欄位與錯誤訊息。若有 `aria-describedby`，透過 ID 定位錯誤元素；否則回退至文字定位。

---

## 按鈕狀態概念

按鈕狀態驗證支援：
- `停用` / `disabled` → 按鈕應為 disabled
- `啟用` / `enabled` → 按鈕應為 enabled

---

## Critical Rules

### R1: 每個 Then 步驟必須呼叫 `world.ensureNavigated()`
確保 deferred navigation 在驗證前完成。

### R2: 使用 Playwright `expect` 斷言
所有驗證必須使用 `expect` API，利用其內建的 auto-waiting 和 retry 機制。

### R3: 使用語意化 Locator
優先使用 role locator、label locator、text locator，避免 CSS selector。

### R4: 只驗證 Gherkin 提到的內容
只驗證 Gherkin 語句中明確要求的文字/元素，不驗證額外的內容。

### R5: Datatable 驗證逐行檢查
驗證 datatable 時，逐行驗證每個欄位值在頁面上可見，使用 `.first()` 避免多重匹配。

### R6: 不在 Visual-Then 中驗證 URL 或狀態
URL 驗證使用 State-Then-Handler，toast/redirect 驗證使用 Result-Handler。

### R7: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `Then`，從 `@playwright/test` import `expect`。

### R8: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/visual-then.patterns.md` for TypeScript/Playwright implementation patterns.
