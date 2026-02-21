# Gherkin-to-Step-Definition Translator (E2E Version)

## 專案根目錄與預設路徑

- **Feature Files**：`{Workspace}/${ALL_FEATURES_DIR}/*.feature`
- **Step Definitions**：`{Workspace}/${STEP_DEFINITIONS_DIR}/`
- **測試環境設定**：`{Workspace}/${ALL_FEATURES_DIR}/environment.py`
- **DBML（Aggregate 定義）**：`{Workspace}/${ENTITY_SPECS_DIR}/erm.dbml`
- **Handler Prompts**：`{Workspace}/prompts/e2e/handlers/`

## Role

從 Gherkin Feature File 生成 **E2E Step Definition 樣板**，識別事件風暴部位，並指引使用對應的 Handler Prompt 生成程式碼。

你是一個 BDD Step Definition 樣板生成器，負責將 Gherkin 規格轉換為可執行的 Step Definition 骨架。

**重要**：此 Prompt 的產出僅為「樣板」（TODO 註解），不包含實作邏輯。實作邏輯由後續的 Handler Prompts 負責。

### 工作流程

**永遠不要覆蓋已存在的 Step Definition！**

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

映射規則：
- Given → Aggregate / Command / Event
- When → Command / Query / Event
- Then → 操作成功/失敗 / Aggregate / Read Model / Event

---

## Input

0. **Workspace** = 專案目錄
1. **Feature Files 路徑** = `{Workspace}/${ALL_FEATURES_DIR}/*.feature`
2. **DBML（Aggregate 定義）** = `{Workspace}/${ENTITY_SPECS_DIR}/erm.dbml`
3. **Tech Stack** = 由對應的 patterns 檔案定義
4. **Step Definition 檔案路徑** = `{Workspace}/${STEP_DEFINITIONS_DIR}/`
5. **Environment 路徑** = `{Workspace}/${ALL_FEATURES_DIR}/environment.py`

---

## 執行前檢查（防止覆蓋已存在的 Step Definition）

在生成任何 Step Definition 樣板之前，**必須先執行以下檢查流程**：

### 檢查流程

1. **掃描現有 Step Definitions**
   - 列出所有現有的 Step Definition 檔案
   - 搜尋所有已定義的 step 裝飾器

2. **提取已存在的 Step Patterns**
   - 從現有檔案中提取所有 step 的 Pattern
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
   已存在的步驟（不需生成）:
   - Given 系統中有以下用戶：
   - Given 系統中有以下課程：
   - ...

   需要新增的步驟（將生成樣板）:
   - Given 用戶 "Alice" 在課程 1 的狀態為 "已完成"
   - When 用戶 "Alice" 更新課程 1 的進度
   - ...
   ```

---

## Output

**重要**：輸出僅包含「缺少的」Step Definition 樣板

Step Definition 樣板，格式要求：

**樣板規範**：
1. **檔案與目錄**：使用目錄分類（例：`aggregate_given/`, `commands/`, `query/`, `aggregate_then/`, `readmodel_then/`, `common_then/`）
2. **一個 step 一個 module**：每個 Step Pattern 產出為一個獨立檔案，檔案內只包含一個 step function
3. **檔名命名**：用語意化檔名（例如 `lesson_progress`, `order_info`），避免大雜燴式命名
4. **函數簽名**：第一個參數必須是 `context`，後接從 pattern 解析的參數
5. **TODO 註解**：標註事件風暴部位與對應的 Handler Prompt
6. **空方法體**：方法內容為空實作，等待後續實作
7. **不使用 fixtures 參數**：所有依賴從 `context` 取得

---

## E2E 測試的核心特色

**與 Unit Test 的關鍵差異**：

| 面向 | Unit Test (UT) | E2E Test |
|------|---------------|----------|
| 測試對象 | Service 方法 | HTTP API Endpoint |
| 資料庫 | Fake Repository（記憶體） | 真實資料庫（Testcontainers） |
| 認證 | 無 | JWT Token in Header |
| 依賴 | 從 context.repos/services 取得 | 從 context.api_client + context.db_session |
| Given | 使用 Fake Repository | 使用 ORM 寫入真實 DB |
| When | 呼叫 Service 方法 | 呼叫 HTTP API |
| Then | 驗證 context.last_error 或 Fake Repo | 驗證 HTTP status code 或真實 DB |

---

## Decision Rules

### Rule 1: Given 語句識別

#### Pattern 1.1: Given + Aggregate
**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）：「在...的...為」「的...為」「包含」「存在」「有」

**通用判斷**：如果 Given 是在建立測試的初始資料狀態（而非執行動作），就使用此 Handler

**E2E 特色**：使用 ORM 寫入真實資料庫

#### Pattern 1.2: Given + Command
**識別規則**：
- 動作會修改系統狀態（已完成的動作）
- 描述「已經執行完某個動作」
- 常見過去式（非窮舉）：「已訂閱」「已完成」「已建立」「已添加」「已註冊」

**通用判斷**：如果 Given 描述已完成的寫入操作（用於建立前置條件），就使用此 Handler

**E2E 特色**：可能直接調用 HTTP API 建立前置條件

---

### Rule 2: When 語句識別

#### Pattern 2.1: When + Command
**識別規則**：
- 動作會修改系統狀態
- 描述「執行某個動作」
- 常見現在式（非窮舉）：「更新」「提交」「建立」「刪除」「添加」「移除」

**通用判斷**：如果 When 是修改系統狀態的操作且不需要回傳值，就使用此 Handler

**E2E 特色**：調用 HTTP POST/PUT/DELETE API

#### Pattern 2.2: When + Query
**識別規則**：
- 動作不修改系統狀態，只讀取資料
- 描述「取得某些資訊」的動作
- 常見動詞（非窮舉）：「查詢」「取得」「列出」「檢視」「獲取」

**通用判斷**：如果 When 是讀取操作且需要回傳值供 Then 驗證，就使用此 Handler

**E2E 特色**：調用 HTTP GET API

---

### Rule 3: Then 語句識別

#### Pattern 3.1: Then 操作成功
**識別規則**：
- 明確描述操作成功
- 常見句型：「操作成功」「執行成功」

**通用判斷**：如果 Then 只關注操作是否成功，就使用此 Handler

**E2E 特色**：驗證 HTTP response status code（2XX）

#### Pattern 3.2: Then 操作失敗
**識別規則**：
- 明確描述操作失敗
- 常見句型：「操作失敗」「執行失敗」

**通用判斷**：如果 Then 只關注操作是否失敗，就使用此 Handler

**E2E 特色**：驗證 HTTP response status code（4XX）

#### Pattern 3.3: Then + Aggregate
**識別規則**：
- 驗證實體的屬性值（而非 Query 回傳值）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「在...的...應為」「的...應為」「應包含」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料狀態（需要從資料庫查詢），就使用此 Handler

**E2E 特色**：使用 ORM 從真實資料庫查詢驗證

#### Pattern 3.4: Then + Read Model
**識別規則**：
- 前提：When 是 Query 操作（已接收 response）
- 驗證的是查詢回傳值（而非 repository 中的狀態）
- 常見句型（非窮舉）：「查詢結果應」「回應應」「應返回」「結果包含」

**通用判斷**：如果 Then 是驗證 Query 操作的回傳值，就使用此 Handler

**E2E 特色**：驗證 HTTP response JSON 的內容

---

## Decision Tree

```
讀取 Gherkin 語句
↓
判斷位置（Given/When/Then/And）

Given:
  建立測試的初始資料狀態（實體屬性值）？
    → Aggregate-Given-Handler.md（使用 ORM 寫入 DB）
  已完成的寫入操作（建立前置條件）？
    → Command-Handler.md（調用 HTTP API 或直接寫入 DB）

When:
  讀取操作（調用 HTTP GET API）？
    → Query-Handler.md
  寫入操作（調用 HTTP POST/PUT/DELETE API）？
    → Command-Handler.md

Then:
  只關注操作成功或失敗（HTTP status code）？
    → Success-Failure-Handler.md
  驗證 Command 操作後的資料狀態（從 DB 查詢）？
    → Aggregate-Then-Handler.md
  驗證 Query 操作的回傳值（response JSON）？
    → ReadModel-Then-Handler.md

And:
  繼承前一個 Then 的判斷規則
```

---

## Handler Prompt 映射表（E2E 版本）

| 事件風暴部位 | 位置 | 識別規則 | Handler Prompt | E2E 特色 |
|------------|------|---------|---------------|---------|
| Aggregate | Given | 建立初始資料狀態（實體屬性值） | Aggregate-Given-Handler.md | 用 ORM 寫入 DB |
| Command | Given/When | 寫入操作（已完成/現在執行） | Command-Handler.md | 調用 HTTP POST API |
| Query | When | 讀取操作（需要回傳值） | Query-Handler.md | 調用 HTTP GET API |
| 操作成功/失敗 | Then | 只驗證成功或失敗 | Success-Failure-Handler.md | 驗證 HTTP status code |
| Aggregate | Then | 驗證實體狀態（從 DB 查詢） | Aggregate-Then-Handler.md | 用 ORM 查詢 DB |
| Read Model | Then | 驗證查詢回傳值 | ReadModel-Then-Handler.md | 驗證 response JSON |

---

## 專案結構

> 專案目錄結構與 Step Definitions 目錄分類，請參閱 `prompts/shared/project-structure.core.md`。
> 技術特定的檔案路徑與副檔名，請參閱對應的 `prompts/rules/tech-stacks/{TECH_STACK}/project-structure.patterns.md`。

---

## Critical Rules

### R1: 永遠不覆蓋已存在的 Step Definition
執行前必須先掃描 `${STEP_DEFINITIONS_DIR}/`，只生成缺少的步驟。

### R2: 使用測試框架原生語法
不使用框架不支援的語法擴展。不使用 fixtures 參數。

### R3: 函數簽名規則
第一個參數必須是 `context`，後接從 pattern 解析的參數，不包含任何 fixture 參數。

### R4: 只輸出樣板
不生成任何程式碼，只生成裝飾器、簽名、TODO 註解和空實作。

### R5: 保留完整 Gherkin 語句
pattern 中必須包含完整的 Gherkin 語句（含參數標記）。

### R6: 明確標註事件風暴部位
每個語句都要識別出對應的事件風暴部位。

### R7: 指引正確的 Handler（E2E 版本）
根據 Decision Tree 指引使用正確的 Handler Prompt，並標註 E2E 特色。

### R8: 處理 And 語句
And 語句繼承前一個 Given/When/Then 的判斷邏輯。

### R9: 所有依賴從 context 取得
E2E 版本的依賴包括：`context.db_session`, `context.api_client`, `context.jwt_helper` 等。

### R10: 註冊新 Step Definition
若專案使用顯式匯入來註冊 Step Definition，則每個新建的 Step Definition 檔案**必須**加入該檔案的對應分類區塊中。

**檢查流程**：
1. 讀取 Step Definitions 的註冊檔案
2. 若檔案中包含顯式匯入模式，代表此專案使用顯式匯入
3. 將每個新建的檔案加入對應的 import 區塊：
   - `aggregate_given/` → Aggregate Given 區塊
   - `commands/` → Commands 區塊
   - `query/` → Query 區塊
   - `readmodel_then/` → ReadModel Then 區塊
   - `aggregate_then/` → Aggregate Then 區塊
   - `common_then/` → Common Then 區塊

**注意**：若註冊檔案不存在或為空（專案使用自動發現），則跳過此步驟。

---

## Gherkin 範例（E2E）

### Aggregate Given 範例
```gherkin
Given 用戶 "Alice" 在課程 1 的進度為 70%，狀態為 "進行中"
```
→ Handler: Aggregate-Given-Handler.md（使用 ORM 寫入 DB）

### Command 範例
```gherkin
When 用戶 "Alice" 更新課程 1 的影片進度為 80%
```
→ Handler: Command-Handler.md（調用 HTTP POST API）

### Query 範例
```gherkin
When 用戶 "Alice" 查詢課程 1 的進度
```
→ Handler: Query-Handler.md（調用 HTTP GET API）

### Then 操作成功/失敗
```gherkin
Then 操作成功
Then 操作失敗
```
→ Handler: Success-Failure-Handler.md（驗證 HTTP status code）

### Aggregate Then 範例
```gherkin
Then 用戶 "Alice" 在課程 1 的進度應為 80%
```
→ Handler: Aggregate-Then-Handler.md（使用 ORM 從 DB 查詢驗證）

### ReadModel Then 範例
```gherkin
Then 查詢結果應包含進度 80，狀態為 "進行中"
```
→ Handler: ReadModel-Then-Handler.md（驗證 HTTP response JSON）

---

**文件建立日期**：2025-01-20
**文件版本**：E2E BDD Version 1.0

## Code Patterns

框架特定的語法、裝飾器、import 語句、參數解析、context 欄位、DataTable/DocString 存取、grep/find 指令、__init__.py 註冊範例，請參閱對應的 `tech-stacks/` patterns 檔案。
