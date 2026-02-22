# Gherkin-to-Step-Definition Translator (System-Actor E2E Version)

## 路徑（從 `prompts/config.toml` 注入）

- **Feature Files**：`${FEATURE_DIR}/*.feature`
- **Step Definitions**：`${STEP_DEFINITIONS_DIR}/`
- **DBML（Aggregate 定義）**：`${ENTITY_SPECS_DIR}/erm.dbml`
- **Prisma Schema**：`${PRISMA_SCHEMA_PATH}`
- **Cucumber Config**：`${CUCUMBER_CONFIG_PATH}`
- **World**：`${WORLD_PATH}`
- **Handler Prompts（System-Actor）**：`prompts/system-actor/e2e-system-actor/handlers/`

## Role

從 Gherkin Feature File 生成 **E2E Step Definition 樣板**，識別事件風暴部位，並指引使用對應的 Handler Prompt 生成程式碼。

你是一個 BDD Step Definition 樣板生成器，負責將 Gherkin 規格轉換為可執行的 Step Definition 骨架。

**重要**：此 Prompt 的產出僅為「樣板」（TODO 註解），不包含實作邏輯。實作邏輯由後續的 Handler Prompts 負責。

### 工作流程

**⚠️ 重要：永遠不要覆蓋已存在的 Step Definition！**

1. **此 Prompt（樣板生成）**：
   - **第一步：檢查現有 Step Definitions**（避免覆蓋）
   - 解析 Feature File，列出所有需要的步驟
   - 對比現有步驟，找出缺少的步驟
   - 識別事件風暴部位（僅針對缺少的步驟）
   - 生成 Step Definition 骨架（裝飾器、方法簽名、TODO 註解）
   - 輸出：包含 TODO 註解的樣板檔案（僅針對缺少的步驟）

2. **後續工作（Handler Prompts）**：
   - 根據標註的 Handler Prompt
   - 實作具體邏輯
   - 替換 TODO 為實際程式碼

---

## Core Mapping

領域模型 → Gherkin（已完成）→ Step Definition 樣板

映射規則（System-Actor 版本）：
- Given → Aggregate（DB 前置資料）/ External Service State（外部服務狀態）
- When → System Command（Write，直接呼叫 Domain Service，有 DB 寫入）/ System Query（Read，直接呼叫 Domain Query Service，無 DB 寫入）
- Then → 操作成功/失敗 / Aggregate（DB 狀態驗證）/ ReadModel（Query Service 回傳值驗證）/ Event（領域事件驗證）

**注意**：System-Actor E2E 測試**不使用 HTTP API**。所有 When 步驟直接呼叫 Domain Service，所有 Then 步驟直接查詢 DB、讀取 `this.lastResult`，或驗證 Domain Event。

**System-Actor 不使用以下 Handler**（屬於 API-Actor 的領域）：
- **HTTP-based ReadModel-Then**（驗證 API 回傳 JSON）：System-Actor 不驗證 HTTP 回應。Write Command 後置條件使用 Aggregate-Then（查 DB），Query Command 後置條件使用 System-ReadModel-Then（讀 `this.lastResult`）。

---

## Input

1. **Feature Files** = `${FEATURE_DIR}/*.feature`
2. **DBML（Aggregate 定義）** = `${ENTITY_SPECS_DIR}/erm.dbml`
3. **Step Definitions** = `${STEP_DEFINITIONS_DIR}/`
4. **Prisma Schema** = `${PRISMA_SCHEMA_PATH}`
5. **Tech Stack** = 由 patterns 文件定義

---

## ⚠️ 執行前檢查（防止覆蓋已存在的 Step Definition）

在生成任何 Step Definition 樣板之前，**必須先執行以下檢查流程**：

### 檢查流程

1. **掃描現有 Step Definitions**
   - 列出所有現有的 Step Definition 檔案
   - 搜尋所有 step 裝飾器定義

2. **提取已存在的 Step Patterns**
   - 從現有檔案中提取所有 step patterns
   - 建立「已存在步驟清單」

3. **解析 Feature File 需要的步驟**
   - 從目標 Feature File 提取所有 Given/When/Then/And 步驟
   - 建立「需要的步驟清單」

4. **對比找出缺少的步驟**
   - 對比「需要的步驟清單」與「已存在步驟清單」
   - 找出「缺少的步驟清單」
   - **只針對缺少的步驟生成樣板**

5. **輸出檢查結果**
   ```
   ✅ 已存在的步驟（不需生成）:
   - Given 系統中有以下網站：
   - Then 操作成功
   - ...

   📝 需要新增的步驟（將生成樣板）:
   - When 系統為網站 "WEB-001" 設定 DNS
   - And 應觸發 DeploymentCompleted 事件：
   - ...
   ```

---

## Output

**重要**：輸出僅包含「缺少的」Step Definition 樣板

Step Definition 樣板，格式：

- 檔案路徑：`${STEP_DEFINITIONS_DIR}/{分類目錄}/{step檔名}`
- 規範：一個 Step Pattern 對應一個 module（檔案內只放一個 step function）

**樣板規範**：
1. **檔案與目錄**：使用目錄分類（例：`aggregate-given/`, `system-commands/`, `system-queries/`, `aggregate-then/`, `read-model-then/`, `event-then/`, `common-then/`）
2. **一個 step 一個 module**：每個 Step Pattern 產出為一個獨立檔案，檔案內只包含一個 step function
3. **檔名命名**：用語意化檔名（例如 `configure_dns`, `deployment_completed`），避免大雜燴
4. **函數簽名**：第一個參數必須是 `context`，後接從 pattern 解析的參數
5. **TODO 註解**：標註事件風暴部位與對應的 Handler Prompt
6. **空方法體**：方法內容為空實作（pass），等待後續實作
7. **不使用 fixtures 參數**：所有依賴從 `context` 取得

---

## E2E 測試的核心特色（System-Actor 版本）

**與 API-Actor E2E 及 Unit Test 的關鍵差異**：

| 面向 | Unit Test (UT) | API-Actor E2E | System-Actor E2E |
|------|---------------|----------------|------------------|
| 測試對象 | Service 方法 | HTTP API Endpoint | Domain Service 方法 |
| 資料庫 | Fake Repository（記憶體） | Real DB (Testcontainers) | Real DB (Testcontainers) |
| 外部服務 | Fake（記憶體） | Fake（記憶體） | Fake（記憶體） |
| 依賴 | context.repos/services | context.api_client + db_session | context.services + db_session |
| Given | 使用 Fake Repository | 使用 ORM 寫入真實 DB | 使用 ORM 寫入真實 DB |
| When | 呼叫 Service 方法 | 呼叫 HTTP API | 呼叫 Domain Service.execute() |
| Then | 驗證 context.last_error 或 Fake Repo | 驗證 HTTP status code 或真實 DB | 驗證 context.last_error 或真實 DB 或 Domain Event |

---

## Decision Rules

### Rule 1: Given 語句識別

#### Pattern 1.1: Given + Aggregate（DB 前置資料）
**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）：「系統中有以下...」「網站...的部署日誌為」

**通用判斷**：如果 Given 是在建立測試的初始資料狀態（DB 資料），就使用此 Handler

**E2E 特色**：使用 ORM 寫入真實 DB

**輸出**：標註 `[事件風暴部位: Aggregate - {EntityName}]`，參考 `Aggregate-Given-Handler.md`

#### Pattern 1.2: Given + External Service State（外部服務狀態）
**識別規則**：
- 描述外部服務或基礎設施的狀態
- 常見句型（非窮舉）：「WordPress 狀態為」「資料庫狀態為」「基礎設施狀態為」「已有以下 DNS 記錄」

**通用判斷**：如果 Given 是設定外部服務的模擬狀態（不寫入 DB），就使用此 Handler

**E2E 特色**：設定 context.external 中的 Fake 實作狀態

**輸出**：標註 `[事件風暴部位: External Service State - {ServiceName}]`，參考 `Aggregate-Given-Handler.md`

---

### Rule 2: When 語句識別

System-Actor 的 When 步驟分為兩類：**Write Command**（有 DB 寫入）與 **Query Command**（唯讀）。

**判斷原則**：若 ES 的 `後置（狀態）` 描述 DB 欄位變更 → Pattern 2.1（Write Command）；若 `後置（狀態）` 描述服務計算輸出（欄位集合、可見狀態、分頁結果等）或為「無」→ Pattern 2.2（Query Command）。

#### Pattern 2.1: When + System Command（Write）
**識別規則**：
- 動作主體是「系統」
- 描述系統自動執行的**有 DB 寫入**內部流程
- 常見句型（非窮舉）：「系統對...移至回收桶」「系統為...建立記錄」「系統為...設定關聯」「系統對...執行部分更新」

**通用判斷**：如果 When 是系統自動執行的有 DB 寫入操作（不經過 HTTP API），就使用此 Handler

**E2E 特色**：直接呼叫 Domain Service.execute() 方法；後置條件使用 Aggregate-Then 驗證 DB 狀態

**輸出**：標註 `[事件風暴部位: System Command - {CommandName}]`，參考 `System-Command-Handler.md`

#### Pattern 2.2: When + System Query（Read）
**識別規則**：
- 動作主體是「系統」
- 描述系統自動執行的**唯讀**內部流程（無 DB 寫入）
- 常見句型（非窮舉）：「系統查詢...的存取權限」「系統以...context 過濾...的回應欄位」「系統解析文章列表可見狀態」「系統對...套用查詢條件」「系統對...執行分頁」「系統驗證...的密碼保護」

**通用判斷**：如果 When 是系統自動執行的唯讀計算操作（不寫入 DB，不經過 HTTP API），就使用此 Handler

**E2E 特色**：直接呼叫 Domain Query Service.execute() 方法；後置條件使用 System-ReadModel-Then 驗證 `this.lastResult`

**輸出**：標註 `[事件風暴部位: System Query - {QueryName}]`，參考 `System-Query-Handler.md`

---

### Rule 3: Then 語句識別

#### Pattern 3.1: Then 操作成功
**識別規則**：
- 明確描述操作成功
- 常見句型：「操作成功」「執行成功」

**通用判斷**：如果 Then 只關注操作是否成功，就使用此 Handler

**E2E 特色**：驗證 context.last_error is None

**輸出**：參考 `Success-Failure-Handler.md`

#### Pattern 3.2: Then 操作失敗
**識別規則**：
- 明確描述操作失敗
- 常見句型：「操作失敗」「執行失敗」

**通用判斷**：如果 Then 只關注操作是否失敗，就使用此 Handler

**E2E 特色**：驗證 context.last_error is not None

**輸出**：參考 `Success-Failure-Handler.md`

#### Pattern 3.3: Then + Aggregate（DB 狀態驗證）
**識別規則**：
- 驗證實體的屬性值（從資料庫查詢）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「網站...的 status 應為」「網站...的 progressPercentage 應為」「部署日誌應包含」「應已設定」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料狀態（需要從資料庫查詢），就使用此 Handler

**E2E 特色**：使用 ORM 從真實 DB 查詢驗證

**輸出**：標註 `[事件風暴部位: Aggregate - {EntityName}]`，參考 `Aggregate-Then-Handler.md`

#### Pattern 3.4: Then + Event（領域事件驗證）
**識別規則**：
- 驗證是否觸發了特定的領域事件
- 常見句型（非窮舉）：「應觸發...事件」「事件應包含」「不應觸發任何事件」
- 通常伴隨 DataTable 描述事件的欄位與值

**通用判斷**：如果 Then 是驗證系統操作後是否發送了預期的 Domain Event，就使用此 Handler

**E2E 特色**：從 context.domain_events 取得已收集的事件

**輸出**：標註 `[事件風暴部位: Domain Event - {EventName}]`，參考 `Event-Then-Handler.md`

#### Pattern 3.5: Then + ReadModel（Query Service 回傳值驗證）
**識別規則**：
- 驗證 Query Service 的輸出（而非 DB 狀態，也非 HTTP 回應）
- 常見句型（非窮舉）：「查詢結果應包含欄位」「查詢結果不應包含欄位」「查詢結果的...應為」「可見狀態集合應包含」「可見狀態集合不應包含」「分頁結果的 total 應為」「分頁結果應包含以下...（依序）」「查詢結果的...應包含...子欄位」

**通用判斷**：如果 Then 是驗證 System Query 操作後的服務回傳值（從 `this.lastResult` 讀取），就使用此 Handler

**E2E 特色**：從 `this.lastResult` 取得 Query Service 的回傳值，不查詢 DB，不使用 HTTP

**輸出**：標註 `[事件風暴部位: ReadModel - {QueryName}]`，參考 `System-ReadModel-Handler.md`

#### ❌ 不適用：HTTP-based ReadModel-Then（驗證 API 回傳 JSON）
System-Actor **不使用 HTTP-based ReadModel-Then**。若 Feature File 中出現驗證 HTTP API 回應 JSON 的 Then 步驟（如 `Then 回應中應包含：`），這屬於 API-Actor 的領域，不應出現在 System-Actor Feature File 中。

---

## Decision Tree

```
讀取 Gherkin 語句
↓
判斷位置（Given/When/Then/And）

Given:
  建立 DB 前置資料（實體屬性值）？
    → Aggregate-Given-Handler.md（使用 ORM 寫入 DB）
  設定外部服務狀態（Fake 狀態）？
    → Aggregate-Given-Handler.md（設定 context.external 的 Fake）

When:
  系統內部操作，有 DB 寫入（Write Command）？
    → System-Command-Handler.md
  系統內部操作，無 DB 寫入（Query Command，如存取控制、欄位過濾、可見範圍解析、分頁）？
    → System-Query-Handler.md

Then:
  只關注操作成功或失敗（Exception 狀態）？
    → Success-Failure-Handler.md
  驗證 Write Command 後的 DB 狀態（從 DB 查詢）？
    → Aggregate-Then-Handler.md
  驗證 Query Command 的服務回傳值（從 this.lastResult 讀取）？
    → System-ReadModel-Handler.md
  驗證是否觸發了領域事件？
    → Event-Then-Handler.md
  ❌ 驗證 HTTP API 回傳 JSON（HTTP-based ReadModel-Then）？
    → 不適用。屬於 API-Actor 的領域。

And:
  繼承前一個 Given/When/Then 的判斷規則
```

---

## Handler Prompt 映射表（System-Actor E2E 版本）

| 事件風暴部位 | 位置 | 識別規則 | Handler Prompt | E2E 特色 |
|------------|------|---------|---------------|---------|
| Aggregate | Given | 建立 DB 初始資料（實體屬性值） | Aggregate-Given-Handler.md | 用 ORM 寫入 DB |
| External Service | Given | 設定外部服務模擬狀態 | Aggregate-Given-Handler.md | 設定 context.external Fake |
| System Command | When | 系統內部操作，**有 DB 寫入** | System-Command-Handler.md | 呼叫 service.execute()；後置 Aggregate-Then |
| System Query | When | 系統內部操作，**無 DB 寫入**（存取控制、欄位過濾、分頁等） | System-Query-Handler.md | 呼叫 query service.execute()；後置 ReadModel-Then |
| 操作成功/失敗 | Then | 只驗證成功或失敗 | Success-Failure-Handler.md | 驗證 context.last_error |
| Aggregate | Then | 驗證 **Write Command** 後的 DB 實體狀態 | Aggregate-Then-Handler.md | 用 ORM 查詢 DB |
| ReadModel | Then | 驗證 **Query Command** 的服務回傳值 | System-ReadModel-Handler.md | 讀取 `this.lastResult`，不查 DB |
| Domain Event | Then | 驗證領域事件是否觸發 | Event-Then-Handler.md | 從 context.domain_events 取得 |

---

## 專案結構

> 專案目錄結構的唯一真實來源（SSOT）：
> - **架構 SSOT**：`${ARCHITECTURE_PATH}`
> - **技術特定結構**：`prompts/rules/tech-stacks/{TECH_STACK}/project-structure.patterns.md`
>
> 本 Prompt 不重複定義專案結構，請直接參照上述 SSOT。

---

## Critical Rules

### R1: 永遠不覆蓋已存在的 Step Definition
執行前必須先掃描 `${STEP_DEFINITIONS_DIR}/`，只生成缺少的步驟。

### R2: 使用原生 BDD 框架語法
- 使用框架原生的 step 裝飾器語法
- 不使用非必要的解析器
- 不使用 fixtures 參數

### R3: 函數簽名規則
- 第一個參數必須是 `context`
- 後接從 pattern 解析的參數
- 不包含任何 fixture 參數

### R4: 只輸出樣板
不生成任何程式碼，只生成裝飾器、簽名、TODO 註解和空實作。

### R5: 保留完整 Gherkin 語句
pattern 中必須包含完整的 Gherkin 語句（含參數標記）。

### R6: 明確標註事件風暴部位
每個語句都要識別出對應的事件風暴部位。

### R7: 指引正確的 Handler（System-Actor E2E 版本）
根據 Decision Tree 指引使用正確的 Handler Prompt，並標註 E2E 特色。

### R8: 處理 And 語句
And 語句繼承前一個 Given/When/Then 的判斷邏輯。

### R9: 所有依賴從 context 取得
System-Actor E2E 版本的依賴包括：`context.db_session`, `context.services`, `context.external`, `context.event_collector`, `context.domain_events` 等。

### R10: 註冊新 Step Definition 到入口檔案
若專案的 step definitions 入口檔案使用**顯式匯入**來註冊 Step Definition（而非框架自動發現），則每個新建的 Step Definition 檔案**必須**加入該檔案的對應分類區塊中。

**檢查流程**：
1. 讀取 step definitions 入口檔案
2. 若檔案中包含顯式匯入模式，代表此專案使用顯式匯入
3. 將每個新建的檔案加入對應的 import 區塊：
   - `aggregate-given/` → Aggregate Given 區塊
   - `system-commands/` → System Commands 區塊
   - `system-queries/` → System Queries 區塊
   - `aggregate-then/` → Aggregate Then 區塊
   - `read-model-then/` → ReadModel Then 區塊
   - `event-then/` → Event Then 區塊
   - `common-then/` → Common Then 區塊

**注意**：若入口檔案不存在或為空（專案使用框架自動發現），則跳過此步驟。

### R11: Step Definitions 獨立目錄

System-Actor 的 Step Definitions 存放在獨立目錄 `${STEP_DEFINITIONS_DIR}`，不與其他 Actor 共用。每個 Actor 擁有自己的 step definitions，即使 Gherkin 語句相同（如 `Given 系統中有以下網站：`），也各自獨立實作。

掃描現有步驟時，僅檢查 `${STEP_DEFINITIONS_DIR}/` 內的檔案，不跨 Actor 檢查。

### R12: 嚴禁建議共用 Step Definitions（與 API-Actor）

**禁止**建議或實作以下行為：

- 修改 `config.cucumber.toml` 或 Cucumber 設定，將 api-actor 與 system-actor 的 step definition 路徑合併（例如建立 `api_and_system` profile）
- 以「共用 Given/Then 步驟」為由，讓 system-actor 的 feature 依賴 api-actor 的 step definitions
- 任何讓 system-actor 測試執行時載入 api-actor step definitions 的 workaround

**正確做法**：System-Actor Feature 所需的所有步驟（Given、When、Then、And）**必須全部**在 `${STEP_DEFINITIONS_DIR}/` 內實作。若某步驟（如 `Given 系統中有以下用戶：`、`Then 操作成功`）在 api-actor 已存在，system-actor 仍須在自身目錄內**獨立實作**一份，不引用、不共用。

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E BDD Version 1.0

## Code Patterns

框架特定的程式碼模式、裝飾器語法、context 欄位、掃描指令等，請參考對應的 patterns 文件。
