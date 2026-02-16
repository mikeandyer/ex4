---
name: orchestrator-formulation
description: Read orchestration decisions (orch.md), auto-discover ES specs and existing features, and generate orchestrator feature files parameterized by the decided patterns.
args: See arguments.yml in this directory
input: ${ORCH_DECISION_PATH} (contains ES paths in "來源 ES 規格") + auto-discovered .feature files under ${SPECS_ROOT_DIR}
output: Orchestrator .feature files (output directory derived from child ES location)
---

# 編排流程規格化（Orchestrator Formulation）

---

## 角色

讀取編排決策文件 `${ORCH_DECISION_PATH}`（由 00-Orchestrator-Discovery 產出），從中提取 ES 規格路徑，自動掃描既有 Feature Files，按照決策產出 Orchestrator Feature Files。

**本階段不做編排模式選型。** 所有編排模式決策（觸發機制、錯誤處理、通訊、整合測試策略）已在 `orch.md` 中確定。本階段專注於：
1. 根據決策生成正確結構的 Feature File
2. 推導驗證欄位
3. 確保步驟重用與 Gherkin 風格一致

---

## 執行流程

### 步驟 1：讀取輸入

**不依賴硬編碼路徑。** ES 路徑從 `orch.md` 提取，Feature Files 自動掃描。

1. 讀取 `${ORCH_DECISION_PATH}`，提取：
   - **來源 ES 規格**：從「來源 ES 規格」章節取得父層 ES 路徑與子層 ES 路徑
   - 每個 Pipeline 的決策：步驟序列、觸發機制、錯誤處理策略、步驟通訊、整合測試策略
   - 成功終態、失敗終態、驗證方式
   - 失敗場景清單

2. 讀取 **orch.md 中記錄的父層 ES 路徑**，提取：
   - Read Models（驗證用的查詢）
   - Aggregate 屬性（驗證欄位的完整定義與型別）

3. 讀取 **orch.md 中記錄的子層 ES 路徑**，提取：
   - 每個 Command 的後置條件（推導驗證欄位）
   - 後置條件驗證對應表

4. **掃描 `${SPECS_ROOT_DIR}/` 下所有 `.feature` 檔案**，掌握：
   - 已定義的 Given / When / Then 步驟（供重用）
   - 既有的 Gherkin 語句風格（保持一致）

   ```
   從 ${SPECS_ROOT_DIR}/ 中找到以下既有 Feature Files：

   specs/features/
   ├── websites-create-website/
   │   ├── create-website.feature
   │   ├── install-wordpress/
   │   │   ├── create-database.feature
   │   │   ├── deploy-wordpress-container.feature
   │   │   └── verify-installation.feature
   │   └── configure-dns/
   │       ├── create-dns-record.feature
   │       ├── register-subdomain-route.feature
   │       └── verify-dns-access.feature
   ...
   ```

5. **推導 Feature File 輸出目錄**：根據子層 ES 所在目錄決定。
   - 例如子層 ES 為 `specs/features/websites-create-website/es.md`
   - → 輸出目錄為 `specs/features/websites-create-website/`（與子層 ES 同級）
   - 用戶可在澄清階段覆蓋此預設

### 步驟 2：推導驗證欄位

對每個 Pipeline，根據 ES 後置條件推導驗證欄位：

**成功終態欄位：**
從子層 ES 最後一個 Command 的後置條件中提取所有寫入的欄位，並對照父層 Read Model 確認可驗證。

```
ConfigureDNS 後置:
- status: ACTIVE                    → GetWebsite.status
- currentStep: CONFIGURE_DNS       → GetWebsite.currentStep
- progressPercentage: 100          → GetWebsite.progressPercentage
- deploymentCompletedAt: (已設定)   → GetWebsite.deploymentCompletedAt
```

**失敗終態欄位（取決於 orch.md 的錯誤處理策略）：**

| 策略 | 驗證欄位來源 |
|------|------------|
| 內部捕獲 | 從錯誤處理 Command 的後置條件提取（如 HandleDeploymentFailure → status: FAILED） |
| 向上傳遞 | 從各 Command 的後置（失敗）提取錯誤訊息模板 |
| Saga 補償 | 驗證補償後的 Aggregate 狀態 + 已清理的外部資源 |

**日誌欄位：**
從每個 Pipeline Command 的後置條件中提取日誌記錄。

**已設定欄位標記：**
對於具體值不可預測的欄位（如 timestamps、auto-generated URLs、passwords），使用 `(已設定)` 標記。此標記告訴 Step Definition：「驗證此欄位非空且已被設定，但不檢查具體值。」

### 步驟 3：生成 Feature File

對每個 Pipeline，根據 orch.md 決策生成 Feature File。

**一次性展示所有 Feature File 草稿（Propose First, Ask Later）。**

```
根據 ${ORCH_DECISION_PATH} 中的決策，已生成以下 Feature Files：

【Pipeline 1: <PipelineName>】
- 觸發：<決策的觸發機制>
- 錯誤處理：<決策的策略>
- 整合測試：<決策的策略>
- Feature File: <pipeline-name>.feature
  - I 個整合場景 + J 個隔離成功場景 + K 個隔離失敗場景

以上有以下不確定處需要確認：
1. ...

請審閱草稿，指出需要修改的地方。
```

---

## Feature File 生成規則

### 整合場景（Integration Scenario）

**僅當 orch.md 整合測試策略為「透過父層 API」或「透過父層管線步驟」時生成。**
策略為「無獨立整合測試」時跳過此 Rule。

#### 透過父層 API 端點

測試「父層 API 觸發 → Pipeline 自動執行 → 透過父層 API 驗證」的端到端流程。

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

#### 透過父層管線步驟

測試「父層管線步驟觸發 → 子管線自動執行 → 透過父層 API 驗證」的串接流程。

```gherkin
Rule: 整合流程 - 父層管線 <父步驟名> 觸發 <Pipeline>

  Example: <成功場景描述>
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>
    And <已建立的資源已完成前置步驟至 <前置步驟名>>
    When <系統對已建立的資源 "X" 執行父層管線>
    Then 操作成功
    # 透過父層 API 驗證子管線執行結果
    When <用戶查詢結果>
    Then 回應中應包含：
      | <驗證子管線成功後的欄位> |
```

**參數來源：**
- 父層 Command 的參數 + Pipeline 所需的額外參數（如 cpu、memory、storage、infrastructureType）
- 額外參數需要加入父層 API 的 request body（在 03-Green-Light 的 Stage 2 實作）

### 隔離成功場景（Isolation Success Scenario）

直接建立資源（繞過 API），然後直接呼叫 Pipeline Service，驗證成功流程。

**所有 Pipeline 通用（不受編排模式影響）。**

**Then/And 慣例**：Command When 後的第一個 Then 只能是 `操作成功` 或 `操作失敗`（或 `操作失敗，錯誤訊息包含 "..."`），後續驗證使用 `And`。

#### 頂層管線（透過父層 API 驗證）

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

#### 子管線（直接驗證內部狀態）

子管線不擁有 API，成功後直接驗證 Aggregate 狀態（Bridge Aggregate Then）：

```gherkin
Rule: 管線隔離 - 完整 <SubPipeline> 子管線成功

  Background:
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>
    And <已建立的資源已完成前置步驟至 <前置步驟名>>

  Example: <成功場景描述>
    When <系統對已建立的資源 "X" 執行子管線>
    Then 操作成功
    And 已建立的資源 "X" 的 <field1> 應為非空值
    And 已建立的資源 "X" 的 <field2> 應為 "<expected_value>"
```

**Background 使用 Setup Given（不透過 API）的原因：**
- 若透過 API 建立資源，可能自動觸發 Pipeline
- 隔離測試需要在「建立後、Pipeline 前」設定 Fake 狀態
- 因此使用 Setup Given 直接呼叫 Domain Service 建立資源

**子管線的 Background 可能需要額外的前置步驟設定：**
- 若 orch.md 觸發機制為「直接呼叫」，Background 需要將資源推進到父管線中該步驟之前的狀態
- 例如 InstallWordPress 子管線需要 Website 已完成 PROVISION_INFRASTRUCTURE

### 隔離失敗場景（Isolation Failure Scenario）

在 Pipeline 執行前設定外部依賴的 Fake 狀態，測試各種失敗處理。

**失敗場景的結構取決於 orch.md 的錯誤處理策略：**

#### 內部捕獲（Internal Catch）

Pipeline 自行捕獲錯誤，呼叫 Error Handler，不拋異常。失敗體現在 Aggregate 最終狀態。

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

`Then 操作成功` 的含義：Pipeline 本身執行成功（內部已處理錯誤，呼叫了 Error Handler）。失敗體現在 Aggregate 的最終狀態。

#### 向上傳遞（Error Propagation）

Pipeline 拋出例外，由呼叫方處理。失敗體現在例外訊息。

```gherkin
Rule: 管線隔離 - 失敗處理

  Background:
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>

  Example: <失敗場景描述>
    Given <已建立的資源 "X" 的外部依賴狀態為 "異常">
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作失敗，錯誤訊息包含 "<預期的錯誤關鍵字>"
```

`Then 操作失敗` 的含義：Pipeline 拋出例外。呼叫方（通常是父層管線）負責捕獲並處理。

#### Saga 補償（Compensation）

Pipeline 捕獲錯誤後，對已完成步驟執行反向操作。

```gherkin
Rule: 管線隔離 - 失敗處理與補償

  Background:
    Given <用戶認證>
    And <使用者 "X" 已建立資源，參數...>

  Example: <失敗場景描述>
    Given <已建立的資源 "X" 的外部依賴狀態為 "異常">
    When <系統對已建立的資源 "X" 執行 Pipeline，參數...>
    Then 操作成功
    # 驗證補償動作已執行
    When <用戶查詢結果>
    Then 回應中應包含：
      | <驗證補償後的狀態> |
    And <驗證補償動作的具體結果>
```

---

## 步驟重用判定

### 可重用的既有步驟

| 步驟類型 | 來源 | 識別規則 |
|----------|------|---------|
| `Given user "X" authenticates successfully` | User-Actor Feature | 用戶認證前置條件 |
| `When user "X" creates/queries/deletes...` | User-Actor Feature | 父層 API 操作 |
| `Then the operation succeeds` | User-Actor Feature | API 操作成功 |
| `Then 操作成功` | System-Actor Feature | 系統操作成功 |
| `Then 操作失敗，錯誤訊息包含 "..."` | System-Actor Feature | 系統操作失敗（向上傳遞用） |
| `Then 回應中應包含：` | System-Actor Feature | API 回應驗證 |
| `Then 日誌應包含：` | System-Actor Feature | 日誌驗證 |

### 需要新增的 Bridge 步驟

| 步驟類型 | 識別規則 | 後續 Handler |
|----------|---------|-------------|
| Setup Given | 「使用者 "X" 已建立 + 資源」 | 直接實作（簡單） |
| Prerequisite Given | 「已建立的 + 資源 + 已完成前置步驟至 + 步驟名」 | Bridge-Given-Handler.md Pattern B |
| Bridge Given | 「已建立的 + 資源 + 外部狀態設定」 | Bridge-Given-Handler.md Pattern A |
| Global State Given | 全域服務狀態（不含資源名稱） | Bridge-Given-Handler.md Pattern C |
| Bridge Command | 「系統對已建立的 + Pipeline 操作」 | Bridge-Command-Handler.md |
| Bridge Query | 「查詢已建立的 + API 查詢」 | Bridge-Query-Handler.md |
| Error Message Then | 「操作失敗，錯誤訊息包含 "..."」 | Success-Failure-Handler.md（擴展版本） |
| Bridge Aggregate Then | 「已建立的 + 資源 + 屬性 + 應為非空值/應為 "..."」 | Aggregate-Then-Handler.md（Bridge 版本） |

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

**Then/And 慣例**：Command When 後的第一個 Then 只能是 `操作成功` 或 `操作失敗`（或 `操作失敗，錯誤訊息包含 "..."`），後續驗證使用 `And`。

```gherkin
# 頂層管線（事件驅動，內部捕獲）
Given 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
Given 已建立的網站 "My Blog" 的基礎設施狀態為 "unavailable"
When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
Then 操作成功
When 查詢已建立的網站 "My Blog" 的部署日誌
Then 日誌應包含：

# 子管線（直接呼叫，向上傳遞 — 成功）
Given 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
Given 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE
When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
Then 操作成功
And 已建立的網站 "My Blog" 的 dbName 應為非空值
And 已建立的網站 "My Blog" 的 wpStatus 應為 "running"

# 子管線（直接呼叫，向上傳遞 — 失敗）
Given 共享 MySQL 狀態為 "unavailable"
When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
Then 操作失敗，錯誤訊息包含 "MySQL"
```

---

## 澄清循環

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
2. **失敗場景取捨**：orch.md 中列出的失敗場景，是否全部產出 Example？還是只挑代表性的？
3. **日誌驗證粒度**：是否每個失敗場景都需要日誌驗證？還是只挑代表性的場景？
4. **整合場景覆蓋**：是否需要整合層的失敗場景（如 API 傳入異常參數）？通常不需要（父層 Feature 已覆蓋）。
5. **驗證欄位範圍**：成功終態/失敗終態應驗證哪些欄位？是否有 orch.md 中未列出的欄位？

---

## 多 Pipeline 處理

當 `${ORCH_DECISION_PATH}` 包含多個 Pipeline 時：

1. 每個 Pipeline 生成獨立的 Feature File
2. Pipeline 之間的依賴關係在各 Feature 的 Background 中處理
3. 先處理無前置依賴的 Pipeline，再處理有前置依賴的

```
Pipeline 處理順序（按 orch.md 中的排列）：
1. DeploymentPipeline（無前置依賴）→ deployment-pipeline.feature
2. InstallWordPressPipeline（子管線）→ install-wordpress-pipeline.feature
3. ConfigureDNSPipeline（子管線）→ configure-dns-pipeline.feature
```

---

## 知識地圖（內部推理用）

**知識地圖僅供內部推理使用，不輸出給用戶。**

```markdown
## Knowledge Map

### Feature Files

#### Feature: <pipeline-name>.feature
- 狀態: clear | partial | missing
- 整合場景: clear | partial | missing | n/a
- 隔離成功場景: clear | partial | missing
- 隔離失敗場景: clear | partial | missing
- 日誌驗證場景: clear | partial | missing
- 驗證欄位推導: clear | partial | missing
- 步驟重用分析: clear | partial | missing
```

### 更新規則

- 每次澄清後更新對應項目狀態。
- `missing` → `partial` → `clear`
- 整合場景為 `n/a` 當 orch.md 整合測試策略為「無獨立整合測試」
- 當某 Feature 的所有子項皆為 `clear`（或 `n/a`），該 Feature 整體標記為 `clear`。

---

## 核心約束

### C1: 以 orch.md 為準
所有 Feature File 結構（整合場景有無、失敗場景驗證方式）必須嚴格依照 `${ORCH_DECISION_PATH}` 中的決策。不覆寫或質疑決策。

### C2: 從 ES 推導驗證欄位
驗證欄位必須可追溯至 ES 規格中的後置條件。不添加 ES 中未定義的欄位。

### C3: Propose First, Ask Later
先一次性產出所有 Feature File 草稿，再針對不確定處進行澄清。不逐條提問。

### C4: 隔離場景必備，整合場景依 orch.md
每個 Pipeline 必須包含隔離場景。整合場景依 orch.md 的整合測試策略決定。

### C5: Setup Given 隔離原則
隔離場景的 Background 必須使用 Setup Given（直接呼叫 Service），不透過 API，避免自動觸發 Pipeline。

### C6: 透過父層 API 驗證
所有後置條件驗證必須透過父層 Read Model（API），不使用內部狀態檢查。

### C7: 重用優先
最大化重用既有 User-Actor 和 System-Actor 的 Given / When / Then 步驟，僅在必要時新增 Bridge 步驟。

---

## 完成條件

當知識地圖所有 Feature File 項目皆為 `clear`：

```
編排流程規格化已完成：
- <輸出目錄>/*.feature（X 個 Pipeline Feature）
  - 共 I 個整合場景 + J 個隔離成功場景 + K 個隔離失敗場景

可進入 Step Template 階段（01-Orchestrator-Step-Templates），
為新增的 Bridge 步驟產出 Step Definition 樣板。
```

---

**文件建立日期**：2026-02-16
**文件更新日期**：2026-02-16
**文件版本**：Orchestrator Formulation Version 2.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
**設計模式**：Decision-Driven Feature Generation
