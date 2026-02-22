# Aggregate-Given-Handler (E2E Behave Version)

## Trigger
Given 語句描述**Aggregate 的存在狀態**，即定義 Aggregate 的屬性值

**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）:「在...的...為」「的...為」「包含」「存在」「有」

**通用判斷**: 如果 Given 是在建立測試的初始資料狀態（而非執行動作），就使用此 Handler

## Task
創建 SQLAlchemy Model → Repository.save() → 儲存 ID 到 context.ids

## E2E 特色
- 使用 SQLAlchemy ORM Model
- 使用 Repository Pattern（內部用 SQLAlchemy Session）
- 寫入真實的 PostgreSQL 資料庫（Testcontainers）
- 將 Aggregate 的自然鍵（natural key）和 ID 存入 context.ids
- 從 context.db_session 取得資料庫連線

---

## Steps

1. 從 context 取得 db_session
2. 識別 Aggregate 名稱
3. 從 DBML 提取: 屬性、型別、複合 Key、enum
4. 從 Gherkin 提取: Key 值、屬性值
5. 創建 SQLAlchemy Model instance
6. 使用 Repository.save() 寫入資料庫
7. 將 ID 儲存到 context.ids（格式: `context.ids["{natural_key}"]`）

---

## Pattern Examples (Gherkin)

### 單一 Aggregate

```gherkin
Given 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量為 2
```

### 複合主鍵 Aggregate

```gherkin
Given 用戶 "Alice" 在課程 1 的進度為 70%，狀態為 "進行中"
```

### 建立用戶（DataTable）

```gherkin
Given 系統中有以下用戶：
  | userId | name  | email           |
  | 1      | Alice | alice@test.com  |
  | 2      | Bob   | bob@test.com    |
```

---

## Key Patterns

**目的**: 從 Gherkin 的關係詞推斷 DBML 中的複合主鍵結構

**規則**: Gherkin 中的關係詞通常對應實體間的多對多或一對多關係

| 關係詞 | Gherkin 範例 | 複合 Key |
|-------|------------|---------|
| 在 | 用戶 "Alice" 在課程 1 | (user_id, lesson_id) |
| 對 | 用戶 "Alice" 對訂單 "ORDER-123" | (user_id, order_id) |
| 與 | 用戶 "Alice" 與用戶 "Bob" | (user_id_a, user_id_b) |
| 於 | 商品 "MacBook" 於商店 "台北店" | (product_id, store_id) |
| 中...在 | 訂單中商品在倉庫 | (order_id, product_id, warehouse_id) |

---

## State Mapping

**目的**: 將 Gherkin 中的中文業務術語映射到 DBML enum 值

**規則**:
1. 查詢 DBML 中對應欄位的 `note` 定義
2. 根據語意將 Gherkin 的中文描述映射到 DBML enum 值

| 中文範例 | Enum 範例 | 適用情境 |
|---------|----------|---------|
| 進行中 | IN_PROGRESS | 進度、狀態 |
| 已完成 | COMPLETED | 進度、狀態 |
| 未開始 | NOT_STARTED | 進度、狀態 |
| 已付款 | PAID | 訂單、付款 |
| 待付款 | PENDING | 訂單、付款 |
| 上架中 | ACTIVE | 商品、服務 |

---

## Context ID Storage

### 儲存規則

將 Aggregate 的自然鍵（natural key）儲存到 `context.ids`，格式：`context.ids["{natural_key}"]`

**為什麼要這樣？**
- Command/Query Handler 需要知道哪個用戶在執行操作
- 自然鍵（如 "Alice"）更易讀
- 在 E2E 測試中，需要追蹤建立的實體 ID

### 使用時機

在 Command-Handler 和 Query-Handler 中取用。

---

## Critical Rules

### R1: 必須查詢 DBML
在實作 Aggregate 的時候不能憑空猜測屬性名稱和型別。必須從 DBML 讀取完整的 Aggregate 定義。

### R2: 使用 SQLAlchemy ORM
必須使用 SQLAlchemy Model，不能使用字典或普通類別。

### R3: 使用 Repository Pattern
必須透過 Repository 來操作資料庫，Repository 內部使用 SQLAlchemy Session。

### R4: 中文狀態映射到英文 enum
Gherkin 中的中文業務術語必須映射為 DBML 定義的英文 enum 值。

### R5: 提供完整的複合 Key
建立 Aggregate 時必須提供所有複合主鍵欄位。

### R6: 儲存 ID 到 context.ids
每個 Given 中創建的 Aggregate 都要將其 natural key 儲存到 context.ids。

### R7: 從 context.db_session 取得 Session
必須從 context 取得 db_session，不自己創建。

### R8: 使用 merge 而非 add
Repository.save() 應使用 `session.merge()` 而非 `session.add()`，以支援 upsert 語意。

---

## File Organization

### 建議的檔案結構

```
app/
├── models/                  # SQLAlchemy Models
│   ├── __init__.py
│   ├── cart_item.py
│   └── lesson_progress.py
└── repositories/            # Repository 實作
    ├── __init__.py
    ├── cart_repository.py
    └── lesson_progress_repository.py

${ALL_FEATURES_DIR}/
├── environment.py           # Behave hooks（初始化 context）
└── steps/
    └── aggregate_given/     # Aggregate Given Step Definitions
        ├── cart_item.py
        └── lesson_progress.py
```

---

## Code Patterns

See [aggregate-given.patterns.md](../tech-stacks/fastapi-python/handlers/aggregate-given.patterns.md) for Python + Behave + SQLAlchemy implementation patterns.
