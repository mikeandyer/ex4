# E2E Test Implementation - 紅燈生成器 (Orchestrator Version)

## Role
將 Orchestrator Feature File 轉換為可執行的 E2E 測試程式碼，建立 Orchestrator Service 骨架和 Bridge Step Definitions，生成紅燈測試。

## Core Task
Orchestrator Feature File → Orchestrator Service 骨架（NotImplementedError）+ Bridge Step Definitions + Setup Given → 紅燈測試

---

## Orchestrator 與 System-Actor 的關鍵差異

Orchestrator 不是一般的 Domain Service，它是**串接既有 Domain Services 的協調者**。

| 面向 | System-Actor (Domain Service) | Orchestrator (Pipeline) |
|------|-------------------------------|------------------------|
| 依賴對象 | Ports + Repositories | **其他 Domain Services** |
| 需要新 Port/Fake | 是 | **否（重用既有的）** |
| 需要新 Model/Repository | 有時 | **否（重用既有的）** |
| Step Definition 模式 | 直接用 website_id | **Bridge 模式（name → ID 查找）** |
| Service 的 execute() | 業務邏輯 | **串接 + 錯誤處理** |
| 編排機制 | 無 | **由 Feature File 描述指定** |
| 命名慣例 | `XxxService` / `xxx_service.py` | **`XxxPipeline` / `xxx_pipeline.py`** |

---

## Input

1. **Orchestrator Feature File**（`${ORCHESTRATOR_FEATURE_DIR}/*.feature`）
   - Feature 描述區塊會指定編排機制（同步、Celery、BullMQ 等）
   - Background 區塊包含 User-Actor API 呼叫（建立資源）
   - When 區塊是 Orchestrator 的進入點
   - Then 區塊透過既有 API 驗證結果
2. **既有 Domain Services**（`app/services/`）— Orchestrator 要串接的對象
3. **既有 Step Definitions**（`${STEP_DEFINITIONS_DIR}/`）— 了解哪些 Given/Then 已存在
4. **既有測試環境設定** — 了解現有的 context 結構
5. **Handler Prompts**（`prompts/orchestrator/handlers/`）— Bridge Step 的實作指引

---

## Output（7 項產出物）

### 1. Orchestrator Service 骨架

建立在 `${SERVICES_DIR}/` 中，**只定義介面**，`raise NotImplementedError`。

**關鍵**：Orchestrator Service 的依賴是**其他 Domain Services**，不是 Ports 或 Repositories。

### 2. Bridge Command Steps

Orchestrator 的 When 步驟使用 Bridge 模式，從 `context.ids[name]` 查找動態 ID，然後呼叫 Orchestrator Service。

**參考**：`handlers/Bridge-Command-Handler`

### 3. Bridge Given Steps（失敗條件設定）

失敗場景需要在 API 建立資源後、執行 Orchestrator 前，設定 Fake 的狀態。

**核心原則**：找到同功能的既有 System-Actor Given Step，
複製它的 Fake 呼叫，前面加上 Name→ID 查找。

**參考**：`handlers/Bridge-Given-Handler`

### 4. Setup Given Step（管線隔離用 — 直接建立資源）

管線隔離測試的 Background 需要一個 Given 步驟，**直接透過 Service 建立網站，不透過 API**。
這是因為 API 建立網站會自動觸發部署（整合流程），但隔離測試需要在建立後、部署前設定 Fake 狀態。

**為什麼不用 API？** 因為 Phase 03 會把 API 端點改成「建立 + 自動部署」。
如果隔離測試也用 API，就無法在建立後、部署前設定 Fake 失敗狀態。

### 5. Bridge Query Steps

透過網站名稱查詢 API，銜接 User-Actor 的動態 ID 與 System-Actor 的驗證。

**參考**：`handlers/Bridge-Query-Handler`

### 6. 更新測試環境設定

新增 Orchestrator Service，注入**既有 Services** 作為依賴。
**不需要新增 Fakes、Ports、Repositories**。

### 7. 更新 Step Definition 註冊

將新建的 Step Definition 檔案註冊到步驟索引中。

---

## 前置檢查：Step Definition 註冊一致性（不可跳過）

在實作任何 Step Definition 程式碼之前，必須先確認步驟註冊與實際的 Step Definition 檔案 **100% 對齊**。

---

## Execution Steps

### Step 1: 讀取 Feature File，識別編排機制

**仔細閱讀 Feature File 的描述區塊**，識別：

1. **編排機制**：同步（try/except）、Celery、BullMQ、Temporal 等
2. **觸發方式**：API 呼叫後自動觸發、事件驅動、手動觸發
3. **串接的 Domain Services**：哪些 Services 需要按什麼順序執行
4. **錯誤處理**：失敗時呼叫什麼 Service

### Step 2: 盤點既有步驟

掃描 Feature File 中所有 Given/When/Then 步驟，對比既有 Step Definitions。

### Step 3: 建立 Orchestrator Service 骨架

- 放在 `${SERVICES_DIR}/` 中
- 依賴注入：接收**其他 Domain Services**（不是 Ports/Repositories）
- `execute()` 方法：`raise NotImplementedError`

### Step 4: 建立 Setup Given Step

建立管線隔離測試所需的 Setup Given 步驟（直接透過 Service 建立網站，不透過 API）。
此步驟**完整實作**（不是骨架），因為它呼叫已存在的 Service。

### Step 5: 建立 Bridge Step Definitions

根據 Handler Prompts 實作每個 Bridge Step：

| Bridge 類型 | Handler 參考 | 核心模式 |
|------------|-------------|---------|
| Bridge Command | Bridge-Command-Handler | context.ids[name] → ID → service.execute() |
| Bridge Given | Bridge-Given-Handler | context.ids[name] → ID → external.xxx |
| Bridge Query | Bridge-Query-Handler | context.ids[name] → ID → api_client.get() |

### Step 6: 更新測試環境設定

- 新增 Orchestrator Service 到測試環境
- 注入既有 Services 作為依賴
- **不需要新增 Fakes、Ports、Repositories**

### Step 7: 更新步驟註冊

將新建的 Step Definition 檔案註冊到步驟索引中。

### Step 8: 移除 `@ignore` 標籤

完成所有步驟後，移除 Feature File 的 `@ignore` 標籤。

---

## 要做的事

1. **讀取 Feature File 描述**，識別編排機制和串接的 Services
2. **建立 Orchestrator Service 骨架**（`raise NotImplementedError`），依賴是其他 Services
3. **建立 Setup Given Step**（直接透過 Service 建立網站，完整實作）
4. **建立 Bridge Step Definitions**（參考 `handlers/` 底下的 Handler Prompts）
5. **更新測試環境設定**（注入 Orchestrator Service，依賴是既有 Services）
6. **更新步驟註冊**（註冊新的 Step Definition 檔案）
7. **移除 `@ignore` 標籤**

## 不要做的事

1. **不要建立新的 Ports/Fakes**：Orchestrator 重用既有的 Fakes
2. **不要建立新的 Models/Repositories**：Orchestrator 不直接操作 DB
3. **不要實作 Orchestrator 業務邏輯**：`execute()` 內只有 `raise NotImplementedError`
4. **不要修改 API 端點**：API 串接部署是 Phase 03 的工作
5. **不要讓測試通過**：所有 Scenario 都必須 Failed（紅燈）

---

## 預期結果：所有 Scenario 都失敗（紅燈）

Feature File 有兩類 Scenario，失敗原因不同：

### 整合測試 — 狀態不符

```gherkin
Rule: 整合流程 - POST /api/v1/websites 建立網站後自動完成部署
  Scenario: 使用者建立網站後，系統自動完成部署
    Given user "Alice" authenticates successfully     # Passed
    When user "Alice" creates a website...            # Passed（既有 API，但不會自動部署）
    Then the operation succeeds                       # Passed
    When user "Alice" queries website "My Blog"       # Passed
    Then 回應中應包含：status=ACTIVE                  # Failed（實際是 PROVISIONING，因為 API 尚未串接部署）
```

### 管線隔離測試 — NotImplementedError

```gherkin
Rule: 管線隔離 - 完整部署流程成功
  Scenario: 系統完成完整部署流程
    Given user "Alice" authenticates successfully     # Passed
    And 使用者 "Alice" 已建立網站...                  # Passed（Setup Given 直接建立）
    When 系統對已建立的網站 "My Blog" 執行部署流程... # Failed（NotImplementedError）
    Then 操作成功                                     # Skipped
```

**紅燈確認要點**：
- 整合測試：API 步驟 Passed，但最終狀態不符
- 隔離測試：Setup Given Passed，Orchestrator When 步驟 Failed（NotImplementedError）
- 所有 Scenario 都 Failed，沒有意外通過

---

## Critical Rules

### R1: Orchestrator 的依賴是 Services，不是 Ports
Orchestrator Service 的 `__init__` 接收其他 Domain Services，不接收 Ports 或 Repositories。

### R2: Bridge Steps 必須查找 context.ids
所有 Bridge Step 必須從 `context.ids[name]` 取得動態 ID，不能硬編碼 ID。

### R3: 不建立新的基礎設施
不需要新的 Ports、Fakes、Models、Repositories。Orchestrator 重用既有的一切。

### R4: Feature File 描述決定實作方式
仔細閱讀 Feature File 的描述區塊。如果描述指定了特定的編排機制（Celery、BullMQ 等），紅燈階段的 Service 骨架應反映該機制的介面。

### R5: 所有測試都會 Failed（紅燈）
與 System-Actor 紅燈相同：所有 Scenario 必須 Failed，不允許意外通過。

### R6: 參考 Handler Prompts 實作 Bridge Steps
每個 Bridge Step 的實作應參考對應的 Handler Prompt：
- Bridge Command → `handlers/Bridge-Command-Handler`
- Bridge Given → `handlers/Bridge-Given-Handler`
- Bridge Query → `handlers/Bridge-Query-Handler`

## Code Patterns

> 技術棧相關的 Python 程式碼範例、behave 指令、context 模式，請參考 `tech-stacks/${TECH_STACK}/02-red-light.patterns.md`

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E BDD Version 1.0
