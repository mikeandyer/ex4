# Aggregate-Then-Handler (System-Actor E2E Core)

## Trigger
Then 語句驗證**Aggregate 的屬性狀態**（從資料庫查詢）

**識別規則**：
- 驗證實體的屬性值（而非 API 回傳值）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「的...應為」「應包含」「應已設定」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料庫狀態，就使用此 Handler

## Task
使用 Repository 從資料庫查詢 Aggregate，驗證其屬性值。

## E2E 特色
- 使用 Repository 從真實資料庫查詢
- 根據 Gherkin 明確提到的欄位進行查詢
- 驗證 Aggregate 的狀態（而非 API response）
- 從測試上下文取得資料庫連線

---

## Steps

1. 從測試上下文取得資料庫 Session
2. 識別 Aggregate 名稱
3. 從 Gherkin 提取查詢條件
4. 使用 Repository 查詢 Aggregate
5. Assert Aggregate 的屬性值

---

## Pattern Examples

### Pattern 1: 驗證數值屬性

```gherkin
And 網站 "WEB-001" 的 progressPercentage 應為 25
```

**意圖**：以 website_id 查詢關聯 Aggregate，驗證數值欄位。

### Pattern 2: 驗證字串狀態

```gherkin
And 網站 "WEB-001" 的 status 應為 "ACTIVE"
```

**意圖**：以 ID 查詢 Aggregate，驗證狀態欄位。

### Pattern 3: 驗證 DataTable 內容

```gherkin
And 網站 "WEB-001" 的部署日誌應包含：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
```

**意圖**：查詢子 Aggregate 集合，逐列驗證每筆記錄的欄位值，需做狀態映射。

### Pattern 4: 驗證欄位已設定（NOT NULL）

```gherkin
And 網站 "WEB-001" 的 WordPress 管理員資訊應已設定：
  | field           | set  |
  | wpAdminUser     | true |
  | wpAdminPassword | true |
```

**意圖**：以 DataTable 列出欄位名稱，驗證每個欄位是否為 NULL / NOT NULL，需做 camelCase 到 snake_case 的映射。

### Pattern 5: 驗證 URL 資訊已設定

```gherkin
And 網站 "WEB-001" 的 URL 資訊應已設定：
  | field        | set  |
  | wordpressUrl | true |
  | wpAdminUrl   | true |
```

**意圖**：同 Pattern 4，但驗證 URL 類欄位。

### Pattern 6: 驗證時間戳已設定

```gherkin
And 網站 "WEB-001" 的 deploymentCompletedAt 應已設定
```

**意圖**：驗證單一時間戳欄位不為 NULL。

---

## Query Strategy

### 根據 Gherkin 明確提到的欄位查詢

**規則**：只使用 Gherkin 中明確提到的欄位來查詢 Aggregate

**範例 1：以 website_id 查詢部署**

```gherkin
And 網站 "WEB-001" 的 progressPercentage 應為 25
```

從 Gherkin 提取：
- 網站: "WEB-001" → website_id

查詢方法命名：`find_by_website_id(website_id)`

**範例 2：以 website_id 查詢部署日誌**

需要先查 Deployment，再查 DeploymentLog（鏈式查詢）。

---

## Field Name Mapping

Feature File 使用 camelCase（ES 風格），資料庫使用 snake_case（Python 風格）。
需要在 Then 步驟中做映射：

| Feature File 欄位 | 資料庫欄位 | Table |
|---|---|---|
| progressPercentage | progress_percentage | deployments |
| deploymentCompletedAt | completed_at | deployments |
| wordpressUrl | wordpress_url | websites |
| wpAdminUrl | wp_admin_url | websites |
| wpAdminUser | wp_admin_user | websites |
| wpAdminPassword | wp_admin_password | websites |

---

## Aggregate-Then vs ReadModel-Then vs Event-Then

| Handler | 驗證來源 | 查詢方式 | 適用場景 |
|---|---|---|---|
| **Aggregate-Then** | 資料庫 | Repository 查詢 | 驗證 Command 後的 Aggregate 狀態 |
| **ReadModel-Then** | API Response | 驗證回傳 JSON | 驗證 Query 端點的回傳結果 |
| **Event-Then** | 事件紀錄 | 查詢事件日誌 | 驗證是否觸發特定 Domain Event |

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

---

## File Organization

建立 Aggregate Then 步驟時，應按驗證目標分類組織：

```
test/steps/
└── aggregate_then/
    ├── {aggregate}_{field}.py           # 單一欄位驗證
    ├── {aggregate}_{collection}.py      # DataTable 集合驗證
    └── {aggregate}_{field_group}.py     # 欄位群組驗證
```

---

## Code Patterns

框架特定的程式碼範例（含 import patterns、assert 語法、context 物件用法、完整程式碼範例）請參考：

→ `tech-stacks/behave-python/handlers/system-aggregate-then.patterns.md`

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Core Version 1.0
