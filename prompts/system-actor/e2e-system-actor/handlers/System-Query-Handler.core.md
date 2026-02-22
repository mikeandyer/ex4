# System-Query-Handler (System-Actor E2E Core)

## Trigger
When 語句描述**系統執行唯讀查詢操作**（System Query）

**識別規則**:
- 動作主體是「系統」而非「用戶」
- 描述系統執行的**唯讀**內部流程（不寫入資料庫）
- 常見句型（非窮舉）：「系統查詢...」「系統解析...」「系統過濾...」「系統套用查詢條件...」「系統執行分頁...」

**通用判斷**: 如果 When 是系統執行**不寫入 DB 的查詢或計算操作**（不經過 HTTP API），就使用此 Handler。若有 DB 寫入，改用 System-Command-Handler。

## Task
直接呼叫 Domain Query Service 方法（不經過 HTTP），捕獲其回傳值，存入共享上下文的結果欄位。

## Key Difference（與其他 Handler 的差異）

| Handler | 操作類型 | DB 寫入 | result 意義 |
|---------|---------|---------|------------|
| **System-Command-Handler** | 寫入 Command | ✅ 有 | 側效果（DB 狀態）才是真正結果，result 僅記錄成功 |
| **System-Query-Handler** | 唯讀 Query | ❌ 無 | 回傳值本身即為結果（visible statuses、filtered data、paginated list 等） |
| API-Actor Command | 透過 HTTP | N/A | HTTP response |

## E2E 特色
- 從共享上下文取得 Domain Query Service 實例
- 直接呼叫 Service 方法（不使用 HTTP）
- 使用錯誤捕獲機制處理業務異常（**必須將「尚未實作」錯誤轉為斷言失敗**）
- 將回傳值存入共享上下文的結果欄位（`this.lastResult`），供 System-ReadModel-Handler 驗證
- 將異常存入共享上下文的錯誤欄位

---

## 實作流程

System-Query-Handler 的任務是**直接呼叫 Domain Query Service 執行系統內部唯讀操作**。

### 步驟

1. **從共享上下文取得對應的 Query Service 實例**
2. **準備參數**（從 Gherkin 語句提取）
3. **使用錯誤捕獲機制呼叫 Service 方法**
4. **成功時：儲存 result 到共享上下文的結果欄位，清空錯誤欄位**
5. **失敗時：儲存 exception 到共享上下文的錯誤欄位，清空結果欄位**
6. **不做任何 assert**（交給 Then 步驟驗證）

---

## 關鍵概念

### 1. result 是查詢回傳值
Query Service 的回傳值是本次操作的**主要產出**（而非 Command 的副作用），必須完整儲存供後續 System-ReadModel-Handler 驗證。

### 2. 錯誤捕獲執行模式
- 捕獲「尚未實作」錯誤，轉為斷言失敗（確保測試框架顯示 Failed 而非 Error）
- 捕獲業務異常（如 permission denied、post not found），存入共享上下文的錯誤欄位
- 成功執行時，存入共享上下文的結果欄位

### 3. 不驗證結果
When 步驟只負責執行查詢並儲存回傳值，不做任何驗證。驗證由 Then 步驟負責：
- **System-Success-Failure-Handler**：驗證操作成功 / 失敗
- **System-ReadModel-Handler**：驗證查詢回傳值的結構與內容

---

## Service 設計原則

### 每個 ES Query Command 對應一個 Query Service

Query Service 的命名慣例與 Command Service 相同，但語意上代表唯讀操作。

### 統一 execute() 介面

所有 System-Actor Query Service 使用統一的 `execute()` 方法名，確保一致的調用模式。

### Port/Adapter Pattern

Domain Query Service 依賴 Port Interface（抽象介面），測試注入 Fake Implementation，生產環境注入 Real Implementation。

---

## Critical Rules

### R1: 不使用 HTTP
System-Actor 的 When 步驟直接呼叫 Service 方法，不經過 HTTP。

### R2: 使用錯誤捕獲包裹（排除「尚未實作」錯誤）
所有 Service 呼叫都必須用錯誤捕獲機制，將結果或異常存入共享上下文。**必須在捕獲一般異常之前，先捕獲「尚未實作」錯誤並轉為斷言失敗**，確保紅燈階段測試框架顯示 Failed（非 Error）。

### R3: 不在 When 中驗證
When 步驟只執行查詢，不做任何 assert。

### R4: 從共享上下文取得 Service
不自己創建 Service instance，從共享上下文的服務容器取得。

### R5: result 完整儲存
Query Service 的回傳值必須**完整**存入 `this.lastResult`，不截斷、不轉換，供後續 ReadModel-Handler 驗證。

### R6: 「尚未實作」錯誤必須轉為斷言失敗
與 System-Command-Handler 相同——「尚未實作」錯誤代表功能尚未實作，不是業務邏輯的失敗，必須重新拋出確保測試框架顯示 Failed。

### R7: Service 方法命名
所有 System-Actor Query Service 使用 `execute()` 方法名（統一介面）。

---

## When 步驟句型建議

| Query Service 類型 | 建議句型 | 範例 |
|------------------|---------|------|
| 存取控制 | `系統查詢 <Aggregate> "<key>" 的存取權限，requesterId "<id>"，requesterRole "<role>"` | `系統查詢文章 "POST-001" 的存取權限，requesterId "alice"，requesterRole "AUTHOR"` |
| 密碼保護驗證 | `系統驗證文章 "<key>" 的密碼保護，providedPassword "<password>"` | `系統驗證文章 "POST-001" 的密碼保護，providedPassword "secret"` |
| 欄位過濾 | `系統以 "<context>" context 過濾 <Aggregate> "<key>" 的回應欄位` | `系統以 "view" context 過濾文章 "POST-001" 的回應欄位` |
| 可見範圍解析 | `系統解析文章列表可見狀態，requesterRole "<role>"，requestedStatus "<status>"` | `系統解析文章列表可見狀態，requesterRole "AUTHOR"，requestedStatus "draft"` |
| 查詢條件套用 | `系統對文章集合套用查詢條件，<params>` | `系統對文章集合套用查詢條件，author "alice"，status "draft"` |
| 分頁 | `系統對文章集合執行分頁，page <n>，per_page <n>，orderby "<field>"，order "<asc/desc>"` | `系統對文章集合執行分頁，page 1，per_page 10，orderby "date"，order "desc"` |

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── system-queries/          # System-Actor Query Step Definitions
    ├── resolve-post-access.ts
    ├── resolve-password-protection.ts
    ├── filter-response-by-context.ts
    ├── resolve-list-visibility.ts
    ├── apply-query-filters.ts
    └── build-paginated-response.ts
```

---

## Code Patterns

> See: `tech-stacks/${TECH_STACK}/handlers/system-query.patterns.md`
