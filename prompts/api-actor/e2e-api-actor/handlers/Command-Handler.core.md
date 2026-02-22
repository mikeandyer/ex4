# Command-Handler (E2E Behave Version)

## Trigger
Given/When 語句執行**寫入操作**（Command）

**識別規則**:
- 動作會修改系統狀態
- 描述「執行某個動作」或「已完成某個動作」
- Given 常見過去式（非窮舉）:「已訂閱」「已完成」「已建立」「已添加」「已註冊」
- When 常見現在式（非窮舉）:「更新」「提交」「建立」「刪除」「添加」「移除」

**通用判斷**: 如果語句是修改系統狀態的操作且不需要回傳值，就使用此 Handler

## Task
調用 HTTP POST/PUT/PATCH/DELETE API

## Key Difference
- **Command**: 修改狀態，調用 HTTP POST/PUT/PATCH/DELETE，不驗證 response
- **Query**: 讀取資料，調用 HTTP GET，需要驗證 response

## E2E 特色
- 從 context.ids 取得 user ID
- 使用 context.jwt_helper 生成 JWT token
- 使用 context.api_client 打真實的 HTTP API
- 將 response 存入 context.last_response 供 Then 驗證

---

## 實作流程

Command Handler 的任務是**透過 HTTP API 執行修改系統狀態的操作**。

### 步驟

1. **從 context.ids 取得用戶 ID**
2. **使用 context.jwt_helper 生成 JWT Token**
3. **構建 Request Body（使用 snake_case）**
4. **執行 HTTP POST/PUT/DELETE 請求**（使用 context.api_client）
5. **儲存 response 到 context.last_response**（不驗證，交給 Then）

---

## Given vs When Command

### 差異說明

**Given + Command (已完成的動作)**:
- 用於建立測試前置條件
- 描述過去已經發生的動作
- 常用過去式：「已訂閱」「已完成」「已建立」「已註冊」

**When + Command (現在執行的動作)**:
- 用於執行被測試的動作
- 描述現在要執行的動作
- 常用現在式：「更新」「提交」「建立」

### 範例對比

```gherkin
# Given: 建立前置條件
Given 用戶 "Alice" 已訂閱旅程 1

# When: 執行被測試動作
When 用戶 "Alice" 更新課程 1 的影片進度為 80%
```

**關鍵**: Given 和 When 的 Command 在程式碼層面類似，都是調用 HTTP API

---

## Pattern Examples (Gherkin)

### When + Command (現在執行的動作)

```gherkin
When 用戶 "Alice" 更新課程 1 的影片進度為 80%
```

### 多參數 Command

```gherkin
When 用戶 "Alice" 建立訂單，配送地址為 "台北市信義區"，付款方式為 "信用卡"
```

### 有 Path Variable 的 Command

```gherkin
When 用戶 "Alice" 取消訂單 "ORDER-123"
```

### Given + Command (已完成的動作)

```gherkin
Given 用戶 "Alice" 已訂閱旅程 1
```

---

## 不需要認證的 API

有些 API 不需要認證（如註冊、登入）。

```gherkin
Given 用戶 "Alice" 已註冊，email 為 "alice@test.com"
```

---

## Critical Rules

### R1: Command 不驗證 Response
在 Command Handler 中只執行請求，不驗證 response（除非是從 response 提取 ID）。

### R2: 參數名稱使用 snake_case
Request body 的欄位名稱使用 snake_case（Python 慣例）。

### R3: 必須從 context.ids 取得 user_id
Command 需要認證時，必須從 context.ids 取得 user_id。

### R4: 必須產生 JWT Token（如果 API 需要認證）
大多數 API 需要認證，必須產生 token。

### R5: 必須儲存 response 到 context.last_response
每個 Command 執行後都要儲存 response 到 context。

### R6: 使用 context.api_client
必須使用 context 中的 api_client，不自己創建。

### R7: 檢查 user_id 是否存在
在從 context.ids 取得 user_id 後，應檢查是否存在。

### R8: HTTP Method 選擇
根據操作類型選擇正確的 HTTP method：
- POST：創建資源
- PUT：完整更新資源
- PATCH：部分更新資源
- DELETE：刪除資源

### R9: API Endpoint Path 必須嚴格遵循 api.yml（Single Source of Truth）

`context.api_client` 的 URL path 必須嚴格遵循 `${API_SPECS_DIR}/api.yml` 定義的 endpoint paths。**`api.yml` 是 API endpoint path 的唯一來源（Single Source of Truth）**，不允許自行發明或變更 path。

#### 如何從 Gherkin 語句找到對應的 API endpoint

`api.yml` 中每個 endpoint 都有一個 `summary` 欄位，該 `summary` 與 Gherkin Feature File 中的語句嚴格對應。利用此對應關係，可以從 Gherkin 語句精確定位到 API endpoint 的 path 和 HTTP method。

**對應流程**：
1. 閱讀 Gherkin 語句（例如：`When 用戶 "Alice" 更新課程 1 的影片進度為 80%`）
2. 在 `${API_SPECS_DIR}/api.yml` 中搜尋 `summary` 欄位，找到語句模板相符的 endpoint
3. 使用該 endpoint 定義的 **HTTP method** 和 **path**

**對應範例**：

| Gherkin 語句 | api.yml summary | api.yml path | HTTP Method |
|---|---|---|---|
| 用戶 "Alice" 建立訂單… | 建立訂單，商品 ID 為 {productId}… | `/orders` | POST |
| 用戶 "Alice" 對訂單 1 進行付款… | 對訂單 {orderId} 進行付款… | `/orders/{orderId}/payments` | POST |
| 用戶 "Alice" 取消訂單 1 | 取消訂單 {orderId} | `/orders/{orderId}/cancellations` | POST |
| 用戶 "Alice" 提交課程 3 的挑戰題作業 | 提交課程 {courseId} 的挑戰題作業 | `/courses/{courseId}/submissions` | POST |
| 用戶 "Alice" 交付課程 1 | 交付課程 {courseId} | `/courses/{courseId}/deliveries` | POST |

**規則**：
- 從 `${API_SPECS_DIR}/api.yml` 查找對應的 endpoint path 和 HTTP method
- 使用 `summary` 欄位與 Gherkin 語句的對應關係來定位 endpoint
- 不要自行發明 path
- 不要更改 api.yml 定義的 path 結構或資源命名

---

## 與 Query-Handler 的區別

| 面向 | Command-Handler | Query-Handler |
|------|----------------|---------------|
| HTTP Method | POST/PUT/PATCH/DELETE | GET |
| 目的 | 修改系統狀態 | 讀取資料 |
| Response 處理 | 只儲存，不驗證 | 儲存後由 ReadModel-Then 驗證 |
| Request Body | 有 | 無（使用 Query Parameters） |

---

## Code Patterns

See [command.patterns.md](../tech-stacks/fastapi-python/handlers/command.patterns.md) for Python + Behave + FastAPI implementation patterns.
