# Aggregate-Then-Handler (E2E Behave Version)

## Trigger
Then 語句驗證**Aggregate 的屬性狀態**（從資料庫查詢）

**識別規則**：
- 驗證實體的屬性值（而非 API 回傳值）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「在...的...應為」「的...應為」「應包含」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料狀態（需要從資料庫查詢），就使用此 Handler

## Task
使用 Repository 從資料庫查詢 Aggregate → Assert 屬性值

## E2E 特色
- 使用 SQLAlchemy Repository 從真實 PostgreSQL 查詢
- 根據 Gherkin 明確提到的欄位進行查詢
- 驗證 Aggregate 的狀態（而非 API response）
- 從 context.db_session 取得資料庫連線

---

## Steps

1. 從 context 取得 db_session
2. 識別 Aggregate 名稱
3. 從 Gherkin 提取查詢條件（通常是複合主鍵）
4. 使用 Repository 查詢 Aggregate
5. Assert Aggregate 的屬性值

---

## Pattern Examples (Gherkin)

### 驗證單一 Aggregate

```gherkin
And 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量應為 2
```

### 驗證多個屬性

```gherkin
And 用戶 "Alice" 在課程 1 的進度應為 80%，狀態應為 "進行中"
```

### 驗證 Aggregate 存在

```gherkin
And 訂單 "ORDER-123" 應存在
```

### 驗證 Aggregate 不存在

```gherkin
And 購物車中應不存在商品 "PROD-001"
```

### 驗證進度（常見情境）

```gherkin
And 用戶 "Alice" 在課程 1 的進度應為 80%
```

### 驗證列表

```gherkin
And 用戶 "Alice" 應有 2 個課程進度記錄
```

---

## Query Strategy

### 根據 Gherkin 明確提到的欄位查詢

**規則**：只使用 Gherkin 中明確提到的欄位來查詢 Aggregate

**範例 1：複合主鍵查詢**

```gherkin
And 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量應為 2
```

從 Gherkin 提取：
- 用戶: "Alice" → user_id（從 context.ids 取得）
- 商品: "PROD-001" → product_id

**範例 2：單一主鍵查詢**

```gherkin
And 訂單 "ORDER-123" 的狀態應為 "已付款"
```

從 Gherkin 提取：
- 訂單: "ORDER-123" → order_id

---

## Repository Query Methods

### 命名規則

Repository 的查詢方法命名應該清晰表達查詢條件：

| Gherkin 查詢條件 | Repository 方法 |
|----------------|----------------|
| 用戶 "Alice" 在課程 1 | find_by_user_and_lesson(user_id, lesson_id) |
| 訂單 "ORDER-123" | find_by_id(order_id) |
| 商品 "PROD-001" | find_by_product_id(product_id) |
| 用戶 "Alice" 的所有訂單 | find_all_by_user(user_id) |

---

## State Mapping

**目的**: 將 Gherkin 中的中文業務術語映射到 DBML enum 值

| 中文範例 | Enum 範例 | 適用情境 |
|---------|----------|---------|
| 進行中 | IN_PROGRESS | 進度、狀態 |
| 已完成 | COMPLETED | 進度、狀態 |
| 未開始 | NOT_STARTED | 進度、狀態 |
| 已交付 | DELIVERED | 課程狀態 |
| 已付款 | PAID | 訂單、付款 |
| 待付款 | PENDING | 訂單、付款 |

---

## Critical Rules

### R1: 使用 Repository 查詢
必須使用 Repository 的查詢方法，不直接使用 Session。

### R2: 只驗證 Gherkin 提到的欄位
只 assert Gherkin 中明確提到的屬性，不驗證額外的欄位。

### R3: 中文狀態映射到英文 enum
Gherkin 中的中文業務術語必須映射為 DBML 定義的英文 enum 值。

### R4: 使用完整的查詢條件
根據 Gherkin 提到的所有條件進行查詢，不能缺少查詢條件。

### R5: 驗證 Aggregate 存在性
如果 Gherkin 要求驗證存在或不存在，要明確檢查。

### R6: 從 context.db_session 取得 Session
必須從 context 取得 db_session，不自己創建。

### R7: 從 context.ids 取得用戶 ID
查詢時使用 context.ids 取得之前儲存的用戶 ID。

### R8: 從資料庫查詢，不使用 API response
Aggregate-Then-Handler 驗證的是資料庫狀態，不是 API response。

### R9: Assert 訊息要清晰
提供清晰的 assert 失敗訊息，方便除錯。

---

## 與 ReadModel-Then-Handler 的區別

| 面向 | Aggregate-Then-Handler | ReadModel-Then-Handler |
|------|-------------------|----------------------|
| 驗證對象 | 資料庫中的 Aggregate | API response 的內容 |
| 資料來源 | SQLAlchemy Repository | context.last_response |
| 使用時機 | Command 操作後驗證狀態 | Query 操作後驗證回傳值 |
| 範例 | And 用戶 "Alice" 在課程 1 的進度應為 80% | And 查詢結果應包含進度 80% |

---

## Code Patterns

See [aggregate-then.patterns.md](../tech-stacks/fastapi-python/handlers/aggregate-then.patterns.md) for Python + Behave + SQLAlchemy implementation patterns.
