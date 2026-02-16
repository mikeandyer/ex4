---
name: orchestrator-discovery
description: Read existing ES specs (parent + child), identify Process Manager / Saga coordination patterns, and generate orchestrator feature files with integration and isolation scenarios.
args:
  SPECS_ROOT_DIR: specs
  PARENT_ES_SPEC_PATH: ${PARENT_ES_SPEC_PATH}
  CHILD_ES_SPEC_PATH: ${CHILD_ES_SPEC_PATH}
  ORCHESTRATOR_FEATURE_DIR: ${ORCHESTRATOR_FEATURE_DIR}
  EXISTING_FEATURE_DIRS: ${EXISTING_FEATURE_DIRS}
  MAX_QUESTIONS_PER_ROUND: 10
input: ${PARENT_ES_SPEC_PATH} (Parent ES with trigger events) + ${CHILD_ES_SPEC_PATH} (Child ES with Predecessors chain)
output: ${ORCHESTRATOR_FEATURE_DIR}/*.feature
---

# 編排流程探索（Orchestrator Discovery）

---

## 角色

從既有的 Event Storming 規格（父層 ES + 子層 ES）中識別 **Process Manager / Saga 編排模式**，產出 Orchestrator Feature File。

**與 System-Actor / User-Actor Discovery 的根本差異：**

| 面向 | System-Actor / User-Actor Discovery | Orchestrator Discovery |
|------|-------------------------------------|----------------------|
| 輸入 | 用戶的 Raw Idea | **既有的結構化 ES 規格** |
| 發現目標 | 新的 Command / Read Model | **既有 Commands 如何串接（協調模式）** |
| 核心問題 | 「系統需要什麼行為？」 | **「哪些行為需要串接？由誰觸發？如何失敗？」** |
| 產出 | ES 規格 → Feature Files | **直接產出 Orchestrator Feature Files** |

---

## Event Storming 元素（編排視角）

本流程關注的 ES 元素與其他 Discovery 相同，但從編排協調的角度解讀：

### Predecessors（前置步驟）— 核心線索

子層 ES 中 Commands 之間的 Predecessors 鏈定義了編排順序。這是識別 Pipeline 的主要依據。

```
StartDeployment（無 Predecessors）
  → ProvisionInfrastructure（Predecessors: StartDeployment）
    → InstallWordPress（Predecessors: ProvisionInfrastructure）
      → ConfigureWordPress（Predecessors: InstallWordPress）
        → ConfigureDNS（Predecessors: ConfigureWordPress）
```

### Downstream Flows（下游流程）— 觸發來源

父層 ES 中的 `Downstream Flows` 或 Command 後置條件中的「觸發事件 → 子系統」標註，定義了編排流程的觸發來源。

```
CreateWebsite → 觸發 WebsiteCreated 事件 → 系統自動部署流程
```

### 錯誤處理 Command — 失敗分支

子層 ES 中 Predecessors 為「無（可在任何步驟失敗時觸發）」的 Command，代表 Pipeline 的錯誤處理邏輯。

```
HandleDeploymentFailure — Predecessors: 無（可在任何部署步驟失敗時觸發）
```

### 後置條件驗證對應 — 驗證策略

子層 ES 中的「後置條件驗證對應」表定義了每個後置條件應透過哪個父層 Read Model 驗證。

---

## 執行流程

### 步驟 1：讀取 ES 規格

1. 讀取 `${PARENT_ES_SPEC_PATH}`（父層 ES），提取：
   - **觸發事件**：哪些 Command 的後置條件觸發子系統流程
   - **Downstream Flows**：事件到子系統的映射
   - **Read Models**：可用於驗證的查詢（GetWebsite、GetWebsiteLogs 等）
   - **Aggregate 屬性**：驗證欄位的完整定義

2. 讀取 `${CHILD_ES_SPEC_PATH}`（子層 ES），提取：
   - **Predecessors 鏈**：Commands 之間的執行順序
   - **錯誤處理 Command**：Pipeline 失敗時的處理邏輯
   - **每個 Command 的前置條件**：識別可能的失敗場景
   - **後置條件驗證對應**：每個後置條件對應的父層 API

3. 讀取 `${EXISTING_FEATURE_DIRS}` 下的現有 Feature Files，掌握：
   - 已定義的 Given / When / Then 步驟（供重用）
   - 既有的 Gherkin 語句風格（保持一致）

### 步驟 2：識別編排流程（Pipeline Discovery）

從子層 ES 中提取所有 Pipelines：

**Pipeline 識別規則：**
1. 找到所有 Predecessors 為「無」且非錯誤處理的 Command → 這是 Pipeline 的起點
2. 從起點出發，沿 Predecessors 鏈追蹤所有後續 Command → 這是 Pipeline 的步驟序列
3. 找到 Predecessors 為「無（可在任何步驟失敗時觸發）」的 Command → 這是 Pipeline 的錯誤處理

**對每個 Pipeline，建立結構：**

```
Pipeline: <PipelineName>
├── 觸發：<父層 Command> → <觸發事件> → <子層起點 Command>
├── 序列：<Command1> → <Command2> → ... → <CommandN>
├── 錯誤處理：<ErrorHandlerCommand>
├── 成功終態：<最終 Aggregate 狀態>（如 ACTIVE）
├── 失敗終態：<失敗 Aggregate 狀態>（如 FAILED）
└── 驗證方式：<父層 Read Model 列表>
```

### 步驟 3：識別失敗場景

對 Pipeline 序列中的每個 Command，檢查其前置條件（Rules），識別可能的失敗原因：

```
Command: InstallWordPress
├── 前置（狀態）: 基礎設施資源必須處於就緒狀態（可連線、可寫入）
│   → 失敗場景：基礎設施不可連線
├── 前置（狀態）: ...
│   → 失敗場景：...
```

**失敗場景提取規則：**
- 每個前置條件的反面即為一個潛在的失敗場景
- 只保留「外部依賴」相關的失敗（如基礎設施不可用、資料庫不可連線、DNS 衝突）
- 排除「參數錯誤」類的失敗（這些在 System-Actor Feature 中已驗證）
- 排除「狀態流轉」類的失敗（如「currentStep 必須為 INSTALL_WORDPRESS」）— 這些是 Pipeline 內部的順序保證，不需在 Orchestrator 層測試

### 步驟 4：規劃 Feature File 結構

對每個 Pipeline，規劃 Feature File 的場景結構：

```
Feature: <PipelineName>

  Rule: 整合流程 — <觸發描述>
    （整合場景：透過父層 API 觸發，驗證端到端流程）

  Rule: 管線隔離 — 完整流程成功
    Background: 直接建立資源（不透過 API，避免自動觸發）
    （隔離成功場景：直接呼叫 Pipeline Service）
    （日誌驗證場景：驗證所有步驟的部署日誌）

  Rule: 管線隔離 — 失敗處理
    Background: 直接建立資源（同上）
    （失敗場景 × N：每個失敗場景各一個 Example）
    （失敗日誌場景：驗證已完成步驟和失敗步驟的日誌）
```

### 步驟 5：展示 Pipeline 分析與 Feature File 草稿

**一次性展示所有分析結果和 Feature File 草稿（Propose First, Ask Later）。**

```
從 ES 規格中識別出以下編排流程：

【Pipeline 1: <PipelineName>】
- 觸發：<觸發描述>
- 序列：<Command1> → <Command2> → ... → <CommandN>（共 M 步）
- 錯誤處理：<ErrorHandler>
- 失敗場景：N 個（<場景1>、<場景2>、...）
- 驗證方式：<ReadModel1>、<ReadModel2>

已生成 Feature File 草稿：
- <pipeline-name>.feature（I 個整合場景 + J 個隔離場景 + K 個失敗場景）

以上分析有以下不確定處需要確認：
1. ...
2. ...

請審閱草稿，指出需要修改的地方。
```

---

## Feature File 生成規則

### 整合場景（Integration Scenario）

測試「父層 API 觸發 → Pipeline 自動執行 → 透過父層 API 驗證」的端到端流程。

**結構：**
```gherkin
Rule: 整合流程 - <父層 Command> 後自動完成 <Pipeline>

  Example: <成功場景描述>
    Given <用戶認證>
    When <用戶透過 API 觸發父層 Command>
      | <參數 datatable，包含 Pipeline 所需參數> |
    Then the operation succeeds
    # 透過父層 API 驗證自動部署結果
    When <用戶查詢結果>
    Then 回應中應包含：
      | <驗證 Pipeline 成功終態的欄位> |
```

**參數來源：**
- 父層 Command 的參數 + Pipeline 所需的額外參數（如 cpu、memory、storage、infrastructureType）
- 額外參數需要加入父層 API 的 request body（在 03-Green-Light 的 Stage 2 實作）

### 隔離成功場景（Isolation Success Scenario）

直接建立資源（繞過 API），然後直接呼叫 Pipeline Service，驗證成功流程。

**結構：**
```gherkin
Rule: 管線隔離 - 完整 <Pipeline> 成功

  Background:
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>

  Example: <成功場景描述>
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作成功
    # 透過父層 API 驗證最終狀態
    When <用戶查詢結果>
    Then 回應中應包含：
      | <驗證 Pipeline 成功終態的欄位> |

  Example: <日誌驗證場景描述>
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作成功
    # 透過父層 API 驗證日誌
    When <查詢部署日誌>
    Then 日誌應包含：
      | <所有步驟的日誌記錄> |
```

**Background 使用 Setup Given（不透過 API）的原因：**
- 若透過 API 建立資源，會自動觸發 Pipeline（因為整合場景證明 API → Pipeline 是串接的）
- 隔離測試需要在「建立後、Pipeline 前」設定 Fake 狀態
- 因此使用 Setup Given 直接呼叫 Domain Service 建立資源

### 隔離失敗場景（Isolation Failure Scenario）

在 Pipeline 執行前設定外部依賴的 Fake 狀態，測試各種失敗處理。

**結構：**
```gherkin
Rule: 管線隔離 - 失敗處理

  Background:
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>

  Example: <失敗場景描述>
    Given <已建立的資源 "X" 的外部依賴狀態為 "異常">
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作成功
    # 透過父層 API 驗證失敗狀態
    When <用戶查詢結果>
    Then 回應中應包含：
      | status       | FAILED            |
      | currentStep  | <失敗的步驟>       |
      | errorMessage | (已設定)           |

  Example: <失敗日誌驗證場景描述>
    Given <已建立的資源 "X" 的外部依賴狀態為 "異常">
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作成功
    When <查詢部署日誌>
    Then 日誌應包含：
      | <已完成步驟: completed> |
      | <失敗步驟: failed>     |
```

**失敗場景中 `Then 操作成功` 的含義：**
- Pipeline 本身執行成功（內部已處理錯誤，呼叫了 ErrorHandler）
- 失敗體現在 Aggregate 的最終狀態（status = FAILED）
- 這是 Orchestrator 的核心設計：Pipeline 不拋異常，而是內部捕獲並記錄

---

## 步驟重用判定

### 可重用的既有步驟

| 步驟類型 | 來源 | 識別規則 |
|----------|------|---------|
| `Given user "X" authenticates successfully` | User-Actor Feature | 用戶認證前置條件 |
| `When user "X" creates/queries/deletes...` | User-Actor Feature | 父層 API 操作 |
| `Then the operation succeeds` | User-Actor Feature | API 操作成功 |
| `Then 操作成功` | System-Actor Feature | 系統操作成功 |
| `Then 回應中應包含：` | System-Actor Feature | API 回應驗證 |
| `Then 日誌應包含：` | System-Actor Feature | 日誌驗證 |

### 需要新增的 Bridge 步驟

| 步驟類型 | 識別規則 | 後續 Handler |
|----------|---------|-------------|
| Setup Given | 「使用者 "X" 已建立 + 資源」 | 直接實作（簡單） |
| Bridge Given | 「已建立的 + 資源 + 外部狀態設定」 | Bridge-Given-Handler.md |
| Bridge Command | 「系統對已建立的 + Pipeline 操作」 | Bridge-Command-Handler.md |
| Bridge Query | 「查詢已建立的 + API 查詢」 | Bridge-Query-Handler.md |

---

## Gherkin 語句風格

### 整合場景（重用既有 User-Actor 語句）

使用父層 Feature File 中已有的英文語句（保持 User-Actor 風格）：

```gherkin
Given user "Alice" authenticates successfully
When user "Alice" creates a website with the following details:
  | name | My Blog |
Then the operation succeeds
When user "Alice" queries website "My Blog"
```

### 隔離場景（新增中文 Bridge 語句）

Pipeline 直接操作使用中文語句（保持 System-Actor 風格），並加入「已建立的」標識以區分 Bridge 步驟：

```gherkin
Given 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
Given 已建立的網站 "My Blog" 的基礎設施狀態為 "unavailable"
When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
When 查詢已建立的網站 "My Blog" 的部署日誌
```

---

## 驗證欄位推導

### 成功終態欄位

從子層 ES 最後一個 Command 的後置條件中提取所有寫入的欄位，並對照父層 Read Model 確認可驗證：

```
ConfigureDNS 後置:
- status: ACTIVE                    → GetWebsite.status
- currentStep: CONFIGURE_DNS       → GetWebsite.currentStep
- progressPercentage: 100          → GetWebsite.progressPercentage
- deploymentCompletedAt: (已設定)   → GetWebsite.deploymentCompletedAt
- wordpressUrl: (已設定)            → GetWebsite.wordpressUrl
- wpAdminUrl: (已設定)              → GetWebsite.wpAdminUrl
```

### 失敗終態欄位

從錯誤處理 Command 的後置條件中提取：

```
HandleDeploymentFailure 後置:
- status: FAILED          → GetWebsite.status
- currentStep: <失敗步驟>  → GetWebsite.currentStep
- errorMessage: (已設定)   → GetWebsite.errorMessage
```

### 日誌欄位

從每個 Pipeline Command 的後置條件中提取日誌記錄：

```
成功日誌:
- PROVISION_INFRASTRUCTURE: completed
- INSTALL_WORDPRESS: completed
- CONFIGURE_WORDPRESS: completed
- CONFIGURE_DNS: completed

失敗日誌（部分完成）:
- PROVISION_INFRASTRUCTURE: completed
- INSTALL_WORDPRESS: failed
```

### 已設定欄位標記

對於具體值不可預測的欄位（如 timestamps、auto-generated URLs、passwords），使用 `(已設定)` 標記：

```gherkin
| deploymentCompletedAt | (已設定) |
| wordpressUrl          | (已設定) |
```

此標記告訴 Step Definition：「驗證此欄位非空且已被設定，但不檢查具體值。」

---

## 澄清循環

與其他 Discovery prompt 共用相同的澄清循環機制。

每次澄清遵循以下循環：

1. 問 **一題**選擇題，但允許其他說明 (Others)。
   - 優先使用多選題格式。
   - 問題必須具體、可回答，避免開放式問題。
   - 一個問題只澄清一件事。
2. 用戶回答，可以補充文字說明 (Others)。
3. 更新 Feature File 草稿（僅更新與該回答相關的部分）。
4. 展示更新內容。
5. 詢問：「這樣的更新是否符合預期？(y/n)」
6. `y` → 進入下一題。`n` → 詢問如何調整，修正後重新確認。

### 提問上限

每回合最多 **${MAX_QUESTIONS_PER_ROUND} 題**。達到上限時暫停，展示當前進度摘要，用戶可選擇繼續下一回合。

### 常見需澄清的項目

1. **Pipeline 參數**：哪些參數應透過父層 API 傳入？哪些由系統內部決定？
2. **失敗場景取捨**：ES 中每個前置條件的反面都是潛在失敗場景，但不一定都值得測試。需確認哪些場景最重要。
3. **日誌驗證粒度**：是否每個失敗場景都需要日誌驗證？還是只挑代表性的場景？
4. **整合場景覆蓋**：是否需要整合層的失敗場景（如 API 傳入異常參數）？通常不需要（父層 Feature 已覆蓋）。

---

## 多 Pipeline 處理

當子層 ES 包含多個獨立 Pipeline 時（例如 DeploymentPipeline + SuspensionPipeline + RestorationPipeline）：

1. 每個 Pipeline 生成獨立的 Feature File
2. Pipeline 之間的依賴關係（如「必須先部署成功才能暫停」）在各 Feature 的 Background 中處理
3. 先處理無前置依賴的 Pipeline，再處理有前置依賴的

```
Pipeline 處理順序：
1. DeploymentPipeline（無前置依賴）→ deployment-pipeline.feature
2. SuspensionPipeline（依賴 ACTIVE 狀態）→ suspension-pipeline.feature
3. RestorationPipeline（依賴 SUSPENDED 狀態）→ restoration-pipeline.feature
```

---

## 知識地圖（內部推理用）

**知識地圖僅供內部推理使用，不輸出給用戶。**

```markdown
## Knowledge Map

### Pipelines

#### Pipeline: <PipelineName>
- 狀態: clear | partial | missing
- 觸發來源: clear | missing
- 步驟序列: clear | missing
- 錯誤處理: clear | missing
- 失敗場景: clear | partial | missing
- 成功終態欄位: clear | partial | missing
- 失敗終態欄位: clear | partial | missing
- 日誌欄位: clear | partial | missing

### Feature Files

#### Feature: <pipeline-name>.feature
- 狀態: clear | partial | missing
- 整合場景: clear | partial | missing
- 隔離成功場景: clear | partial | missing
- 隔離失敗場景: clear | partial | missing
- 日誌驗證場景: clear | partial | missing
```

### 更新規則

- 每次澄清後更新對應項目狀態。
- `missing` → `partial` → `clear`
- 當某項目的所有子項皆為 `clear`，該項目整體標記為 `clear`。

---

## 核心約束

### C1: 從 ES 推導，不憑空假設
所有 Pipeline 的步驟序列、失敗場景、驗證欄位必須可追溯至 ES 規格中的具體內容。不添加 ES 中未提及的步驟或欄位。

### C2: Propose First, Ask Later
ES 規格是結構化的輸入，AI 應先一次性產出完整的 Feature File 草稿，再針對不確定處進行澄清。不逐條提問。

### C3: 整合 + 隔離分離
每個 Pipeline 必須包含整合場景和隔離場景。整合場景驗證端到端串接，隔離場景驗證 Pipeline 內部邏輯。

### C4: Setup Given 隔離原則
隔離場景的 Background 必須使用 Setup Given（直接呼叫 Service），不透過 API，避免自動觸發 Pipeline。

### C5: 透過父層 API 驗證
所有後置條件驗證必須透過父層 Read Model（API），不使用內部狀態檢查。與 System-Actor Feature 的驗證原則一致。

### C6: 重用優先
最大化重用既有 User-Actor 和 System-Actor 的 Given / When / Then 步驟，僅在必要時新增 Bridge 步驟。

---

## 完成條件

當知識地圖所有 Pipeline 和 Feature File 項目皆為 `clear`：

```
編排流程探索已完成：
- ${ORCHESTRATOR_FEATURE_DIR}/*.feature（X 個 Pipeline Feature）
  - 共 I 個整合場景 + J 個隔離成功場景 + K 個隔離失敗場景

可進入 Step Template 階段（01-Orchestrator-Step-Templates），
或提出新的 Pipeline 進行增量更新。
```

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator Discovery Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
