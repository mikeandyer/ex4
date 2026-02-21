# ReadModel-Then-Handler (E2E Version)

## Trigger
Then 語句驗證**Query 的 API 回傳結果**

**識別規則**:
- 前提: When 是 Query 操作（已接收 response）
- 驗證的是 API 回傳值（而非資料庫中的狀態）
- 常見句型（非窮舉）:「查詢結果應」「回應應」「應返回」「結果包含」

**通用判斷**: 如果 Then 是驗證 Query 操作的回傳值，就使用此 Handler

## Task
從 context.last_response 取得 response，驗證 response JSON 的內容

## E2E 特色
- 從 context.last_response 取得 HTTP response
- 使用 response.json() 解析回傳的 JSON
- 驗證 API 回傳值（而非資料庫狀態）

## Critical Rule
不重新調用 API，使用 When 中儲存的 response

---

## Pattern Examples

### 驗證單一記錄

```gherkin
When 用戶 "Alice" 查詢課程 1 的進度
Then 操作成功
And 查詢結果應包含進度 80，狀態為 "進行中"
```

**INTENT**: 從 response JSON 取得欄位值，驗證進度與狀態。中文狀態需映射為英文 enum。

### 驗證列表

```gherkin
When 用戶 "Alice" 查詢購物車中的所有商品
Then 操作成功
And 查詢結果應包含 2 個商品
And 第一個商品的 ID 應為 "PROD-001"，數量為 2
```

**INTENT**: 先驗證列表長度，再驗證列表中特定元素的欄位值。

### 驗證嵌套結構

```gherkin
When 用戶 "Alice" 查詢訂單 "ORDER-123" 的詳情
And 查詢結果應包含用戶名稱為 "Alice"
And 查詢結果應包含訂單狀態為 "已付款"
And 查詢結果應包含金額 1000
```

**INTENT**: 驗證 response JSON 中多個不同欄位的值。每個 Then/And 步驟各自驗證一個欄位。

### 驗證空結果

```gherkin
When 用戶 "Bob" 查詢購物車中的所有商品
Then 操作成功
And 查詢結果應為空列表
```

**INTENT**: 驗證列表欄位長度為 0。

---

## Nested Structure

### 驗證嵌套物件

```gherkin
And 查詢結果的配送資訊應包含地址為 "台北市"，收件人為 "Alice"
```

**INTENT**: 從 response JSON 中取得嵌套物件（如 shipping），驗證其子欄位。

### 驗證列表中的物件

```gherkin
And 查詢結果應包含 2 個商品
And 第一個商品的 ID 為 "PROD-001"，數量為 2
And 第二個商品的 ID 為 "PROD-002"，數量為 1
```

**INTENT**: Gherkin 中「第一個」「第二個」是 1-based，需轉換為 0-based 索引存取列表元素。

---

## Query Failure

```gherkin
Given 用戶 "Alice" 未訂閱課程 1
When 用戶 "Alice" 查詢課程 1 的進度
Then 操作失敗
And 錯誤訊息應為 "無權限查詢此課程"
```

**INTENT**: Query 失敗時，使用 Success-Failure-Handler 驗證 status code，錯誤訊息驗證從 response JSON 中取得。

---

## Critical Rules

### R1: 使用 When 中的 response
不重新調用 API，使用 context.last_response 中儲存的 response。

**INTENT**: 驗證已執行的 Query 結果，不應重新發送 HTTP 請求。

### R2: 只驗證 Gherkin 提到的欄位
只 assert Gherkin 中明確提到的欄位，不驗證額外欄位。

### R3: 欄位名稱使用 snake_case
Response 的欄位名稱使用 snake_case。

### R4: 列表索引注意
Gherkin 中「第一個」「第二個」是 1-based，程式碼中是 0-based。

### R5: 驗證列表長度
在驗證列表元素之前，先驗證長度，避免 IndexError。

### R6: 可以合併多個 And 的驗證
如果多個 And 驗證同一個 response 的不同欄位，每個 step 都從 context.last_response 取得。

### R7: 使用 response.json() 解析 JSON
必須使用 response.json() 方法解析 JSON 回傳值。

### R8: 從 API response 驗證，不查詢資料庫
ReadModel-Then-Handler 驗證的是 API response，不是資料庫狀態（那是 Aggregate-Then-Handler 的工作）。

### R9: Assert 訊息要清晰
提供清晰的 assert 失敗訊息，方便除錯。

---

## 與 Aggregate-Then-Handler 的區別

| 面向 | ReadModel-Then-Handler | Aggregate-Then-Handler |
|------|----------------------|-------------------|
| 驗證對象 | API response 的內容 | 資料庫中的 Aggregate |
| 資料來源 | context.last_response | Repository |
| 使用時機 | Query 操作後驗證回傳值 | Command 操作後驗證狀態 |
| 範例 | And 查詢結果應包含進度 80% | And 用戶 "Alice" 在課程 1 的進度應為 80% |

---

## 驗證 DataTable

```gherkin
And 查詢結果應包含:
  | 用戶名稱 | 訂單ID      | 金額 | 狀態   |
  | Alice    | ORDER-123   | 1000 | 已付款 |
```

**INTENT**: 遍歷 DataTable 的每一行，驗證 response JSON 中對應欄位的值。中文狀態需映射為英文 enum。

---

## Code Patterns

框架特定的程式碼範例請參考 `tech-stacks/${TECH_STACK}/handlers/readmodel-then.patterns.md`。
