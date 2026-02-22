# Aggregate-Then-Handler (System-Actor E2E Core)

## Trigger
Then 語句驗證**Aggregate 的屬性狀態**（從資料庫查詢）

**識別規則**：
- 驗證實體的屬性值（而非 API 回傳值）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「的...應為」「應包含」「應已設定」「應為空」「不應為空」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料庫狀態，就使用此 Handler

## Task
使用 Repository 從資料庫查詢 Aggregate（含關聯實體），驗證其屬性值。

## E2E 特色
- 使用 Repository 從真實資料庫查詢
- 根據 Gherkin 明確提到的欄位進行查詢
- 驗證 Aggregate 的狀態（而非 API response）
- 從測試上下文取得資料庫連線
- **每個 Then 步驟獨立完成查詢與驗證**（不依賴前置 When 查詢步驟）

---

## Steps

1. 從測試上下文取得資料庫 Session
2. 識別 Aggregate 名稱與 ID（從 Gherkin 提取）
3. 使用 Repository 查詢 Aggregate（含需要的關聯實體）
4. 對查詢結果做必要的映射（enum 轉換、欄位名稱映射等）
5. Assert 屬性值

---

## Pattern Examples

### Pattern 1: 驗證單一屬性值

```gherkin
And 文章 "POST-001" 的 status 應為 "draft"
```

**意圖**：以 ID 查詢 Aggregate，驗證單一欄位。步驟定義內部查詢資料庫、做 enum 映射（如 `DRAFT` → `"draft"`）、然後 assert。

### Pattern 2: 驗證數值屬性

```gherkin
And 網站 "WEB-001" 的 progressPercentage 應為 25
```

**意圖**：以 ID 查詢關聯 Aggregate，驗證數值欄位。

### Pattern 3: 驗證關聯實體屬性

```gherkin
And 文章 "POST-001" 的 author 應為 "Alice"
```

**意圖**：查詢 Aggregate 並 JOIN 關聯實體（如 Post → User），驗證關聯實體的屬性（如 `User.username`）。步驟定義內部負責 JOIN 與映射。

### Pattern 4: 驗證集合包含

```gherkin
And 文章 "POST-001" 的 categories 應包含 1 和 2
```

**意圖**：查詢 Aggregate 的多對多關聯（如 Post ↔ Term），驗證關聯 ID 集合是否包含指定值。

### Pattern 5: 驗證集合為空

```gherkin
And 文章 "POST-001" 的 categories 應為空
```

**意圖**：驗證 Aggregate 的關聯集合為空（無任何關聯記錄）。

### Pattern 6: 驗證 DataTable 內容（子 Aggregate 集合）

```gherkin
And 網站 "WEB-001" 的部署日誌應包含：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
```

**意圖**：查詢子 Aggregate 集合，逐列驗證每筆記錄的欄位值。

### Pattern 7: 驗證 Key-Value DataTable（Meta 資料）

```gherkin
And 文章 "POST-001" 的 meta 應包含：
  | key        | value        |
  | custom_key | custom_value |
```

**意圖**：查詢 Aggregate 的 metadata 集合，驗證是否包含指定的 key-value 對。

### Pattern 8: 驗證欄位已設定（NOT NULL）

```gherkin
And 文章 "POST-001" 的 password 應已設定
```

**意圖**：驗證單一欄位值不為 NULL，不驗證具體值。適用於系統自動產生的值（如密碼雜湊、時間戳記）。

### Pattern 9: 驗證欄位不為空

```gherkin
And 文章 "POST-001" 的 slug 不應為空
```

**意圖**：驗證欄位值不為空字串且不為 NULL。

### Pattern 10: 驗證多欄位已設定（DataTable）

```gherkin
And 網站 "WEB-001" 的管理員資訊應已設定：
  | field           | set  |
  | wpAdminUser     | true |
  | wpAdminPassword | true |
```

**意圖**：以 DataTable 列出欄位名稱，驗證每個欄位是否為 NULL / NOT NULL。

---

## Query Strategy

### 每個 Then 步驟獨立查詢

**規則**：每個 Aggregate-Then 步驟**獨立完成查詢與驗證**，不依賴前置的 When 查詢步驟。System-Actor 不使用 Query-Then 分離模式（那是 API-Actor 的 HTTP 查詢模式）。

**範例 1：單一實體查詢**

```gherkin
And 文章 "POST-001" 的 status 應為 "draft"
```

步驟定義內部：
1. 從 Gherkin 提取：文章 "POST-001" → post_id
2. 查詢 `Post` 實體
3. 映射 enum 值（`DRAFT` → `"draft"`）
4. Assert `post.status === "draft"`

**範例 2：關聯實體查詢**

```gherkin
And 文章 "POST-001" 的 author 應為 "Alice"
```

步驟定義內部：
1. 從 Gherkin 提取：文章 "POST-001" → post_id
2. 查詢 `Post` 並 JOIN `User`
3. Assert `post.author.username === "Alice"`

**範例 3：多對多關聯查詢**

```gherkin
And 文章 "POST-001" 的 categories 應包含 1 和 2
```

步驟定義內部：
1. 從 Gherkin 提取：文章 "POST-001" → post_id，termId 1, 2
2. 查詢 `Post` 並 JOIN `TermRelationship` → `Term`
3. 從 term_relationships 篩選 taxonomy = CATEGORY 的 term_ids
4. Assert 包含指定 ID

---

## Field Name Mapping

Feature File 使用 camelCase（ES 風格），資料庫使用 snake_case（Python 風格）。
需要在 Then 步驟中做映射：

| Feature File 欄位 | 資料庫欄位 | Table |
|---|---|---|
| progressPercentage | progress_percentage | deployments |
| deploymentCompletedAt | completed_at | deployments |
| wordpressUrl | wordpress_url | websites |

---

## Aggregate-Then vs Event-Then vs ReadModel-Then

| Handler | 驗證來源 | 查詢方式 | 適用場景 |
|---|---|---|---|
| **Aggregate-Then** | 資料庫 | Repository 查詢（含關聯 JOIN） | 驗證 **Command** 後的 Aggregate DB 狀態（含關聯實體） |
| **Event-Then** | 事件紀錄 | 查詢事件日誌 | 驗證是否觸發特定 Domain Event |
| **ReadModel-Then** | `this.lastResult` | 讀取 Query Service 回傳值 | 驗證 **Query** 的服務輸出（欄位結構、集合成員、分頁計數） |

> **注意**：
> - Command 後置條件 → Aggregate-Then（查 DB）。
> - Query 後置條件 → ReadModel-Then（讀 `this.lastResult`）。
> - 當驗證的屬性來自關聯實體（如 Post 的 author 來自 User 表），Aggregate-Then 步驟定義內部負責 JOIN 與映射，Feature File 中不需要額外的查詢步驟。

---

## Critical Rules

### R1: 使用 Repository 查詢
必須使用 Repository 的查詢方法，不直接使用 Session。

### R2: 只驗證 Gherkin 提到的欄位
只 assert Gherkin 中明確提到的屬性。

### R3: 驗證 Aggregate 存在性
先確認查詢結果不為 None，再訪問屬性。

### R4: 從測試上下文取得 Session
必須從測試上下文取得資料庫 Session。

### R5: camelCase → snake_case 映射
Feature File 使用 camelCase，資料庫使用 snake_case，需做欄位名稱映射。

### R6: Assert 訊息要清晰
提供清晰的 assert 失敗訊息，方便除錯。

### R7: 不使用 API Response
System-Actor 的 Then 步驟驗證的是資料庫狀態，不是 HTTP response。

### R8: 每個 Then 步驟獨立完成查詢與驗證
不依賴前置的 When 查詢步驟。System-Actor 的 Feature File 中不應出現「查詢」類的 When 步驟——When 步驟僅用於執行 Domain Service Command。

---

## File Organization

建立 Aggregate Then 步驟時，應按驗證目標分類組織：

```
${STEP_DEFINITIONS_DIR}/
└── aggregate_then/
    ├── {aggregate}_{field}.*           # 單一欄位驗證
    ├── {aggregate}_{collection}.*      # 集合驗證（categories, tags）
    ├── {aggregate}_{meta}.*            # Meta key-value 驗證
    └── {aggregate}_{field_group}.*     # 欄位群組驗證（NOT NULL DataTable）
```

---

## Code Patterns

框架特定的程式碼範例（含 import patterns、assert 語法、context 物件用法、完整程式碼範例）請參考：

→ `tech-stacks/${TECH_STACK}/handlers/system-aggregate-then.patterns.md`

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Core Version 1.1
