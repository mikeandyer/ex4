# System-ReadModel-Handler (System-Actor E2E Core)

## Trigger
Then 語句驗證**System Query Service 的回傳值結構與內容**

**識別規則**：
- 驗證查詢服務的輸出（而非資料庫狀態，也不是 HTTP API 回應）
- 描述「查詢結果應包含 / 不應包含某欄位或值」
- 常見句型（非窮舉）：「查詢結果應包含欄位」「查詢結果不應包含欄位」「查詢結果的...應為」「可見狀態集合應包含」「分頁結果的 total 應為」

**通用判斷**：
- 如果 Then 驗證的是 **System Query Service** 的回傳值 → 使用此 Handler（讀 `this.lastResult`）
- 如果 Then 驗證的是 **Command 執行後的 DB 狀態** → 改用 System-Aggregate-Then-Handler（查 DB）
- 如果 Then 驗證的是 **HTTP API 回應 JSON** → 那是 API-Actor 的 ReadModel-Then，不屬於 System-Actor

## Task
從共享上下文的 `this.lastResult` 取得 Query Service 的回傳值，驗證其結構與內容。

## Key Difference（與其他 Handler 的差異）

| Handler | 資料來源 | 適用場景 |
|---------|---------|---------|
| **System-Aggregate-Then-Handler** | 資料庫（Prisma） | Command 後的 DB 狀態驗證 |
| **System-ReadModel-Handler** | `this.lastResult`（Service 回傳值） | Query Service 的輸出驗證 |
| API-Actor ReadModel-Then | HTTP response JSON | HTTP API 回應欄位驗證 |

---

## E2E 特色
- **不查詢資料庫**：直接從 `this.lastResult` 讀取 Query Service 的回傳值
- **不使用 HTTP**：不呼叫任何 HTTP endpoint
- 驗證 Domain Object 的欄位存在性、欄位值、集合成員、集合計數
- **每個 Then 步驟獨立完成驗證**（不依賴前置 When 查詢步驟以外的結果）

---

## Steps

1. 確認 `this.lastResult` 不為 null（若為 null 代表操作失敗，此步驟不應被執行）
2. 從 `this.lastResult` 取得對應的回傳值
3. 執行欄位存在性 / 值 / 集合驗證
4. Assert 結果

---

## Pattern Examples

### Pattern 1: 驗證欄位存在

```gherkin
And 查詢結果應包含欄位 "title"
```

**意圖**：驗證 Query Service 回傳的 Domain Object 中包含指定欄位（值不為 undefined）。

### Pattern 2: 驗證欄位不存在

```gherkin
And 查詢結果不應包含欄位 "password"
```

**意圖**：驗證 Query Service 回傳的 Domain Object 中不包含指定欄位（或欄位值為 undefined / null）。適用於欄位過濾服務（如 FilterResponseByContext）。

### Pattern 3: 驗證欄位值

```gherkin
And 查詢結果的 "status" 應為 "publish"
```

**意圖**：驗證 Domain Object 的特定欄位值。

### Pattern 4: 驗證集合包含

```gherkin
And 可見狀態集合應包含 "publish"
And 可見狀態集合應包含 "draft"
```

**意圖**：驗證 Query Service 回傳的集合（如 visibleStatuses: string[]）中包含指定元素。

### Pattern 5: 驗證集合不包含

```gherkin
And 可見狀態集合不應包含 "private"
And 可見狀態集合不應包含 "trash"
```

**意圖**：驗證集合中不包含指定元素。

### Pattern 6: 驗證分頁計數

```gherkin
And 分頁結果的 total 應為 5
And 分頁結果的 totalPages 應為 3
```

**意圖**：驗證 BuildPaginatedResponse 回傳的分頁元數據。

### Pattern 7: 驗證分頁結果順序（DataTable）

```gherkin
And 分頁結果應包含以下文章 ID（依序）：
  | postId   |
  | POST-003 |
  | POST-002 |
  | POST-001 |
```

**意圖**：驗證分頁結果中的 Aggregate ID 順序（用於 orderby 測試）。

### Pattern 8: 驗證欄位為渲染格式（子欄位）

```gherkin
And 查詢結果的 "content" 應包含 "rendered" 子欄位
And 查詢結果的 "content" 不應包含 "raw" 子欄位
```

**意圖**：驗證回傳物件中巢狀欄位的存在性（用於 FilterResponseByContext 的 view / edit / embed context 測試）。

---

## Aggregate-Then vs ReadModel-Then 決策指引

| 後置條件描述 | 應使用的 Handler |
|-----------|----------------|
| `文章 "POST-001" 的 status 應為 "TRASH"` | Aggregate-Then（DB 狀態） |
| `查詢結果不應包含欄位 "password"` | ReadModel-Then（Service 回傳值） |
| `可見狀態集合應包含 "publish"` | ReadModel-Then（Service 回傳值） |
| `分頁結果的 total 應為 5` | ReadModel-Then（Service 回傳值） |
| `文章 "POST-001" 的 categories 應包含 1 和 2` | Aggregate-Then（DB 狀態） |

**判斷原則**：後置條件的資料來自資料庫（Command 副作用）→ Aggregate-Then；資料來自 Query Service 的計算輸出 → ReadModel-Then。

---

## Critical Rules

### R1: 不查詢資料庫
System-ReadModel-Handler 讀取 `this.lastResult`，不使用 Prisma 或任何 Repository 查詢 DB。

### R2: 不使用 HTTP
不呼叫任何 HTTP endpoint。

### R3: 先確認 lastResult 存在
在存取 `this.lastResult` 屬性前，先確認其不為 null，提供清晰的錯誤訊息。

### R4: 只驗證 Gherkin 提到的欄位
只 assert Gherkin 中明確提到的屬性，不額外驗證其他欄位。

### R5: Assert 訊息要清晰
提供清晰的 assert 失敗訊息，說明期望值與實際值，方便除錯。

### R6: 不依賴 Aggregate-Then 結果
每個 ReadModel-Then 步驟獨立從 `this.lastResult` 取值，不與 Aggregate-Then 步驟共享中間狀態。

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── read-model-then/
    ├── query-result-field-exists.ts       # 欄位存在性驗證
    ├── query-result-field-value.ts        # 欄位值驗證
    ├── visible-statuses-contains.ts       # 可見狀態集合驗證
    ├── paginated-result-total.ts          # 分頁計數驗證
    ├── paginated-result-order.ts          # 分頁排序驗證
    └── nested-field-exists.ts             # 巢狀欄位存在性驗證
```

---

## Code Patterns

> See: `tech-stacks/${TECH_STACK}/handlers/system-readmodel.patterns.md`
