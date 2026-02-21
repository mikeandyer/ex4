# Bridge-Command-Handler (Orchestrator E2E Version)

## Trigger
When 語句描述**系統對「已建立的」資源執行 Orchestrator 操作**

**識別規則**：
- 語句中包含「已建立的」+ 資源名稱（而非 ID）
- 動作主體是「系統」
- 描述的是一個**編排流程**（串接多個 Domain Services），而非單一操作
- 常見句型（非窮舉）：「系統對已建立的網站 "..." 執行部署流程」

**通用判斷**：如果 When 是 Orchestrator 執行編排流程，且使用資源名稱（非 ID）來識別，就使用此 Handler

## 與 System-Command-Handler 的差異

| 面向 | System-Command-Handler | Bridge-Command-Handler |
|------|----------------------|----------------------|
| ID 來源 | Gherkin 參數直接帶 ID（如 "WEB-001"） | **context.ids[name] 查找動態 ID** |
| 呼叫對象 | 單一 Domain Service | **Orchestrator Service（串接多個 Services）** |
| 前置動作 | 無 | **Name → ID 查找 + 可能需要 DB 查詢取得相關屬性** |
| 使用場景 | System-Actor Feature（直接用 ID） | **Orchestrator Feature（Background 產生動態 ID）** |

## Task
從 context.ids 查找動態 ID → 呼叫 Orchestrator Service

---

## 實作流程

### 步驟

1. **從 Gherkin 參數取得資源名稱**（如 `website_name = "My Blog"`）
2. **從 context.ids 查找動態 ID**（如 `website_id = context.ids["My Blog"]`）
3. **若找不到 ID，raise ValueError**（表示 Background 步驟未正確執行）
4. **（可選）從 DB 查詢相關屬性**（如需要 subdomain，可從 Repository 查詢）
5. **從測試環境取得 Orchestrator Service**
6. **使用 try/except 呼叫 service.execute()**
7. **成功時：儲存 result，清空 error**
8. **失敗時：儲存 exception，清空 result**

---

## 關鍵概念

### 1. Name → ID 查找（Bridge 的核心）

Background 步驟（User-Actor）已透過 API 建立資源，ID 存在 context.ids 中。
例如：When user "Alice" creates a website with name "My Blog"
→ POST /api/v1/websites → response 的 ID 被存入 context.ids["My Blog"]

### 2. Try/Except 執行模式（與 System-Command-Handler 相同）

- 成功時：儲存結果，清空錯誤
- NotImplementedError：轉為 AssertionError
- 其他 Exception：儲存為錯誤，清空結果

### 3. 不在 When 中驗證

When 只執行操作和儲存結果，不做 assert。驗證留給 Then 步驟。

---

## Pattern Examples

### Pattern 1: 執行部署流程（多參數）

```gherkin
When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
```

### Pattern 2: 執行簡單編排（單參數）

```gherkin
When 系統對已建立的網站 "My Blog" 執行備份流程
```

### Pattern 3: 需要從 DB 查詢相關屬性

```gherkin
When 系統對已建立的網站 "My Blog" 執行完整部署流程
```

---

## Critical Rules

### R1: 必須從 context.ids 查找 ID
不能硬編碼 ID，必須使用 Bridge 模式（name → ID）。

### R2: 找不到 ID 時 raise ValueError
不能忽略，必須明確報錯。

### R3: NotImplementedError 必須轉為 AssertionError
與 System-Command-Handler 相同。

### R4: 從測試環境取得 Orchestrator Service
不自己建立 Service instance。

### R5: 不在 When 中驗證
When 只執行操作，不做 assert。

### R6: Orchestrator Service 使用 execute() 方法
統一介面，與 System-Actor Services 一致。

## Code Patterns

> 技術棧相關的 Python 程式碼範例、context.ids/context.services 用法，請參考 `tech-stacks/${TECH_STACK}/handlers/bridge-command.patterns.md`

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E BDD Version 1.0
