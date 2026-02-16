# Gherkin-to-Step-Definition Translator (E2E Behave Version)

## 專案根目錄與預設路徑

- **Feature Files**：`{Workspace}/${ALL_FEATURES_DIR}/*.feature`
- **Step Definitions**：`{Workspace}/${STEP_DEFINITIONS_DIR}/`
- **Behave Environment**：`{Workspace}/${ALL_FEATURES_DIR}/environment.py`
- **DBML（Aggregate 定義）**：`{Workspace}/${ENTITY_SPECS_DIR}/erm.dbml`
- **Handler Prompts**：`{Workspace}/prompts/e2e/handlers/`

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
   - 生成 Step Definition 骨架（behave 裝飾器、方法簽名、TODO 註解）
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
3. **Tech Stack** = Python + Behave + FastAPI TestClient + SQLAlchemy + Testcontainers
4. **Step Definition 檔案路徑** = `{Workspace}/${STEP_DEFINITIONS_DIR}/`
5. **Environment 路徑** = `{Workspace}/${ALL_FEATURES_DIR}/environment.py`

---

## ⚠️ 執行前檢查（防止覆蓋已存在的 Step Definition）

在生成任何 Step Definition 樣板之前，**必須先執行以下檢查流程**：

### 檢查流程

1. **掃描現有 Step Definitions**
   ```bash
   # 列出所有現有的 Step Definition 檔案
   find ${STEP_DEFINITIONS_DIR} -type f -name "*.py"

   # 或使用 grep 搜尋所有 @given, @when, @then 裝飾器
   grep -r "@given\|@when\|@then" ${STEP_DEFINITIONS_DIR}/
   ```

2. **提取已存在的 Step Patterns**
   - 從現有檔案中提取所有 `@given('...')`, `@when('...')`, `@then('...')` 的 Pattern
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
   - Given 系統中有以下用戶：
   - Given 系統中有以下課程：
   - ...

   📝 需要新增的步驟（將生成樣板）:
   - Given 用戶 "Alice" 在課程 1 的狀態為 "已完成"
   - When 用戶 "Alice" 更新課程 1 的進度
   - ...
   ```

---

## Output

**重要**：輸出僅包含「缺少的」Step Definition 樣板

Step Definition 樣板，格式：

```python
# ${STEP_DEFINITIONS_DIR}/{分類目錄}/{step檔名}.py
# 規範：一個 Step Pattern 對應一個 Python module（檔案內只放一個 step function）

from behave import given, when, then

@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    """
    TODO: [事件風暴部位: {部位類型} - {名稱}]
    TODO: 參考 {Handler-檔名}.md 實作
    TODO: 參考 Aggregate/Table: {Aggregate名稱} (若為 DB 相關)
    """
    pass
```

**樣板規範**：
1. **檔案與目錄**：使用目錄分類（例：`aggregate_given/`, `commands/`, `query/`, `aggregate_then/`, `readmodel_then/`, `common_then/`）
2. **一個 step 一個 module**：每個 Step Pattern 產出為一個獨立 `.py` 檔，檔案內只包含一個 step function（可命名為 `step_impl`）
3. **檔名命名**：用語意化檔名（例如 `lesson_progress.py`, `order_info.py`），避免 `steps.py` 這類大雜燴
4. **函數簽名**：第一個參數必須是 `context`，後接從 pattern 解析的參數
5. **TODO 註解**：標註事件風暴部位與對應的 Handler Prompt
6. **空方法體**：方法內容為 `pass`，等待後續實作
7. **不使用 fixtures 參數**：所有依賴從 `context` 取得

---

## E2E 測試的核心特色

**與 Unit Test 的關鍵差異**：

| 面向 | Unit Test (UT) | E2E Test |
|------|---------------|----------|
| 測試對象 | Service 方法 | HTTP API Endpoint |
| 資料庫 | Fake Repository（記憶體） | PostgreSQL (Testcontainers) |
| 認證 | 無 | JWT Token in Header |
| 依賴 | 從 context.repos/services 取得 | 從 context.api_client + context.db_session |
| Given | 使用 Fake Repository | 使用 SQLAlchemy 寫入真實 DB |
| When | 呼叫 Service 方法 | 呼叫 HTTP API |
| Then | 驗證 context.last_error 或 Fake Repo | 驗證 HTTP status code 或真實 DB |

---

## Behave 語法重點

### 參數解析

Behave 原生支援參數解析（不需要 `parsers.parse()`）：

```python
from behave import given

# 字串參數：使用引號
@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    # user_name: str (自動解析)
    # lesson_id: int (由 :d 指定)
    # progress: int (由 :d 指定)
    pass

# 參數類型標記：
# {param}      - 字串（預設）
# {param:d}    - 整數
# {param:f}    - 浮點數
# {param:w}    - 單字（不含空格）
# "{param}"    - 帶引號的字串
```

### Context 取得依賴（E2E 版本）

#### 什麼是「依賴」？什麼是「從 context 取得」？

「依賴」就是「你需要用到的工具」。一個 step function 要完成工作，它**依賴**（需要）某些工具：

```
step function 需要什麼工具？
├── db_session   ← 要跟資料庫互動，需要這個工具
├── api_client   ← 要發 HTTP 請求，需要這個工具
└── jwt_helper   ← 要產生 JWT token，需要這個工具
```

「從 context 取得依賴」就是說：這些工具不是 step function 自己建立的，而是從 `context` 拿現成的。

#### context 是什麼？誰建立的？

`context` 不是我們建立的，是 **Behave 框架自己建立並自動傳給我們的**：

```
Behave 框架（自動做的事）：
│
├── 1. Behave 自己建立一個 context 物件
│      context = behave.runner.Context()    ← Behave 建立的，不是你建立的
│
├── 2. 呼叫 environment.py 時，自動傳入這個 context
│      before_scenario(context, scenario)   ← Behave 傳給你的
│          │
│          │  environment.py 在這裡「往 context 上面放工具」：
│          │  context.db_session = _SessionLocal()   （放入 DB 連線工具）
│          │  context.api_client = TestClient(app)   （放入 HTTP 請求工具）
│          │  context.jwt_helper = JwtHelper()       （放入 JWT 產生工具）
│          │  就像媽媽在出門前，把東西放進書包
│
└── 3. 呼叫 step function 時，也自動傳入「同一個」context
       step_impl(context, user_name, ...)   ← Behave 傳給你的（同一個書包）
           │
           │  step function 在這裡「從 context 上面拿工具」：
           │  db = context.db_session        （從書包拿出 DB 連線工具）
           │  就像小孩到學校後，從書包裡拿東西出來用
```

**重要**：`context` 這個名字是 Behave 框架的慣例，就像 Python 的 `self` 一樣。
技術上可以改名（例如改叫 `abc`），但沒有人會這樣做。
step function 的第一個參數永遠會收到 Behave 傳來的同一個 context 物件。

#### 為什麼要特別強調「從 context 取得」？

因為在另一個測試框架 **pytest** 裡，取得依賴的方式不同 ——
pytest 用 **fixtures 參數**（把工具寫在函數參數裡，框架自動注入）。
但 **Behave 不支援 fixtures**，所以必須手動從 `context` 拿：

```python
@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    # ✅ Behave 的方式：從 context 取得依賴（手動從書包拿）
    db_session = context.db_session
    api_client = context.api_client
    jwt_helper = context.jwt_helper

    # ❌ 錯誤：不能像 pytest 那樣把依賴放在參數裡（Behave 不支援這樣寫）
    # def step_impl(context, user_name, lesson_id, progress, db_session):
```

### Context 狀態欄位（E2E 版本）

以下是 `environment.py` 的 `before_scenario()` 放進 context 書包裡的所有東西：

```python
# ${ALL_FEATURES_DIR}/environment.py - before_scenario 初始化

# === 狀態（step function 之間傳遞資料用）===
context.last_error = None        # When 寫入、Then 讀取
context.last_response = None     # HTTP Response
context.query_result = None      # When(Query) 寫入、Then(ReadModel) 讀取
context.ids = {}                 # 名稱 → ID 映射
context.memo = {}                # 其他臨時狀態

# === 依賴（工具，step function 從 context 拿來用）===
context.db_session = _SessionLocal()     # SQLAlchemy Session（操作資料庫的工具）
context.api_client = TestClient(app)     # FastAPI TestClient（發 HTTP 請求的工具）
context.jwt_helper = JwtHelper()         # JWT Token 生成器（產生認證 token 的工具）
context.repos = SimpleNamespace()        # Repositories（資料存取層）
context.services = SimpleNamespace()     # Services（商業邏輯層）
```

### DataTable / DocString

Behave 自動將 DataTable 和 DocString 填充到 context：

```python
# DataTable
@given('系統中有以下課程：')
def step_impl(context):
    # context.table 自動填充
    for row in context.table:
        lesson_id = int(row['lessonId'])
        name = row['name']
        # ...

# DocString
@given('用戶 "{user_name}" 的個人簡介為：')
def step_impl(context, user_name):
    # context.text 自動填充
    bio = context.text
    # ...
```

---

## 常見 Step Definition 範例（E2E 版本）

### Aggregate Given（建立前置資料 - 寫入 DB）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/lesson_progress.py

from behave import given

@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    TODO: 使用 SQLAlchemy 寫入真實 PostgreSQL
    TODO: 參考 Aggregate/Table: LessonProgress
    """
    pass
```

### Command（執行 HTTP API）

```python
# ${STEP_DEFINITIONS_DIR}/commands/video_progress.py

from behave import when

@when('用戶 "{user_name}" 更新課程 {lesson_id:d} 的影片進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    """
    TODO: [事件風暴部位: Command - update_video_progress]
    TODO: 參考 Command-Handler.md 實作
    TODO: 調用 HTTP POST API，使用 JWT Token
    """
    pass
```

### Query（執行 HTTP GET API）

```python
# ${STEP_DEFINITIONS_DIR}/query/lesson_progress.py

from behave import when

@when('用戶 "{user_name}" 查詢課程 {lesson_id:d} 的進度')
def step_impl(context, user_name, lesson_id):
    """
    TODO: [事件風暴部位: Query - get_lesson_progress]
    TODO: 參考 Query-Handler.md 實作
    TODO: 調用 HTTP GET API，將 response 存入 context
    """
    pass
```

### Success/Failure（驗證 HTTP Status Code）

```python
# ${STEP_DEFINITIONS_DIR}/common_then/success.py

from behave import then

@then("操作成功")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_response.status_code
    """
    pass
```

### Aggregate Then（驗證 DB 狀態）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_then/lesson_progress.py

from behave import then

@then('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度應為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Then-Handler.md 實作
    TODO: 使用 SQLAlchemy 從 PostgreSQL 查詢驗證
    TODO: 參考 Aggregate/Table: LessonProgress
    """
    pass
```

### ReadModel Then（驗證 HTTP Response）

```python
# ${STEP_DEFINITIONS_DIR}/readmodel_then/lesson_progress.py

from behave import then

@then('查詢結果應包含進度 {progress:d}，狀態為 "{status}"')
def step_impl(context, progress, status):
    """
    TODO: [事件風暴部位: Read Model]
    TODO: 參考 ReadModel-Then-Handler.md 實作
    TODO: 驗證 context.last_response.json()
    """
    pass
```

---

## Decision Rules

### Rule 1: Given 語句識別

#### Pattern 1.1: Given + Aggregate
**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）：「在...的...為」「的...為」「包含」「存在」「有」

**通用判斷**：如果 Given 是在建立測試的初始資料狀態（而非執行動作），就使用此 Handler

**E2E 特色**：使用 SQLAlchemy 寫入真實 PostgreSQL

**輸出**：
```python
@given('學生 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    TODO: 使用 SQLAlchemy 寫入真實 PostgreSQL
    TODO: 參考 Aggregate/Table: LessonProgress
    """
    pass
```

#### Pattern 1.2: Given + Command
**識別規則**：
- 動作會修改系統狀態（已完成的動作）
- 描述「已經執行完某個動作」
- 常見過去式（非窮舉）：「已訂閱」「已完成」「已建立」「已添加」「已註冊」

**通用判斷**：如果 Given 描述已完成的寫入操作（用於建立前置條件），就使用此 Handler

**E2E 特色**：可能直接調用 HTTP API 建立前置條件

**輸出**：
```python
@given('用戶 "{user_name}" 已訂閱旅程 {journey_id:d}')
def step_impl(context, user_name, journey_id):
    """
    TODO: [事件風暴部位: Command - subscribe_journey]
    TODO: 參考 Command-Handler.md 實作
    TODO: 可調用 HTTP API 或直接寫入 DB
    """
    pass
```

---

### Rule 2: When 語句識別

#### Pattern 2.1: When + Command
**識別規則**：
- 動作會修改系統狀態
- 描述「執行某個動作」
- 常見現在式（非窮舉）：「更新」「提交」「建立」「刪除」「添加」「移除」

**通用判斷**：如果 When 是修改系統狀態的操作且不需要回傳值，就使用此 Handler

**E2E 特色**：調用 HTTP POST/PUT/DELETE API

**輸出**：
```python
@when('學生 "{user_name}" 更新課程 {lesson_id:d} 的影片進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    """
    TODO: [事件風暴部位: Command - update_video_progress]
    TODO: 參考 Command-Handler.md 實作
    TODO: 調用 HTTP POST API，使用 JWT Token
    """
    pass
```

#### Pattern 2.2: When + Query
**識別規則**：
- 動作不修改系統狀態，只讀取資料
- 描述「取得某些資訊」的動作
- 常見動詞（非窮舉）：「查詢」「取得」「列出」「檢視」「獲取」

**通用判斷**：如果 When 是讀取操作且需要回傳值供 Then 驗證，就使用此 Handler

**E2E 特色**：調用 HTTP GET API

**輸出**：
```python
@when('學生 "{user_name}" 查詢課程 {lesson_id:d} 的進度')
def step_impl(context, user_name, lesson_id):
    """
    TODO: [事件風暴部位: Query - get_lesson_progress]
    TODO: 參考 Query-Handler.md 實作
    TODO: 調用 HTTP GET API
    """
    pass
```

---

### Rule 3: Then 語句識別

#### Pattern 3.1: Then 操作成功
**識別規則**：
- 明確描述操作成功
- 常見句型：「操作成功」「執行成功」

**通用判斷**：如果 Then 只關注操作是否成功，就使用此 Handler

**E2E 特色**：驗證 HTTP response status code（2XX）

**輸出**：
```python
@then("操作成功")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_response.status_code
    """
    pass
```

#### Pattern 3.2: Then 操作失敗
**識別規則**：
- 明確描述操作失敗
- 常見句型：「操作失敗」「執行失敗」

**通用判斷**：如果 Then 只關注操作是否失敗，就使用此 Handler

**E2E 特色**：驗證 HTTP response status code（4XX）

**輸出**：
```python
@then("操作失敗")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_response.status_code >= 400
    """
    pass
```

#### Pattern 3.3: Then + Aggregate
**識別規則**：
- 驗證實體的屬性值（而非 Query 回傳值）
- 描述「某個東西的某個屬性應該是某個值」
- 常見句型（非窮舉）：「在...的...應為」「的...應為」「應包含」

**通用判斷**：如果 Then 是驗證 Command 操作後的資料狀態（需要從資料庫查詢），就使用此 Handler

**E2E 特色**：使用 SQLAlchemy 從真實 PostgreSQL 查詢驗證

**輸出**：
```python
@then('學生 "{user_name}" 在課程 {lesson_id:d} 的進度應為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Then-Handler.md 實作
    TODO: 使用 SQLAlchemy 從 PostgreSQL 查詢驗證
    TODO: 參考 Aggregate/Table: LessonProgress
    """
    pass
```

#### Pattern 3.4: Then + Read Model
**識別規則**：
- 前提：When 是 Query 操作（已接收 response）
- 驗證的是查詢回傳值（而非 repository 中的狀態）
- 常見句型（非窮舉）：「查詢結果應」「回應應」「應返回」「結果包含」

**通用判斷**：如果 Then 是驗證 Query 操作的回傳值，就使用此 Handler

**E2E 特色**：驗證 HTTP response.json() 的內容

**輸出**：
```python
@then('查詢結果應包含進度 {progress:d}，狀態為 "{status}"')
def step_impl(context, progress, status):
    """
    TODO: [事件風暴部位: Read Model]
    TODO: 參考 ReadModel-Then-Handler.md 實作
    TODO: 驗證 context.last_response.json()
    """
    pass
```

---

## Decision Tree

```
讀取 Gherkin 語句
↓
判斷位置（Given/When/Then/And）

Given:
  建立測試的初始資料狀態（實體屬性值）？
    → Aggregate-Given-Handler.md（使用 SQLAlchemy 寫入 DB）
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
  驗證 Query 操作的回傳值（response.json()）？
    → ReadModel-Then-Handler.md

And:
  繼承前一個 Then 的判斷規則
```

---

## Handler Prompt 映射表（E2E 版本）

| 事件風暴部位 | 位置 | 識別規則 | Handler Prompt | E2E 特色 |
|------------|------|---------|---------------|---------|
| Aggregate | Given | 建立初始資料狀態（實體屬性值） | Aggregate-Given-Handler.md | 用 SQLAlchemy 寫入 DB |
| Command | Given/When | 寫入操作（已完成/現在執行） | Command-Handler.md | 調用 HTTP POST API |
| Query | When | 讀取操作（需要回傳值） | Query-Handler.md | 調用 HTTP GET API |
| 操作成功/失敗 | Then | 只驗證成功或失敗 | Success-Failure-Handler.md | 驗證 HTTP status code |
| Aggregate | Then | 驗證實體狀態（從 DB 查詢） | Aggregate-Then-Handler.md | 用 SQLAlchemy 查詢 DB |
| Read Model | Then | 驗證查詢回傳值 | ReadModel-Then-Handler.md | 驗證 response.json() |

---

## Behave 專案結構（E2E 版本）

```
app/
├── models/                    # SQLAlchemy ORM Models
├── repositories/              # SQLAlchemy Repositories
├── services/                  # Services
├── api/                       # FastAPI endpoints
└── main.py                    # FastAPI app

${ENTITY_SPECS_DIR}/
└── erm.dbml                   # DBML 規格

${ALL_FEATURES_DIR}/
├── environment.py              # hooks：初始化 context（Testcontainers + DB）
├── helpers/                    # JWT Helper 等輔助工具
├── steps/                      # Step Definitions（目錄分類 + 一個 step 一個 module）
│   ├── aggregate_given/
│   ├── commands/
│   ├── query/
│   ├── aggregate_then/
│   ├── readmodel_then/
│   └── common_then/
└── *.feature                   # Feature files
```

---

## Critical Rules

### R1: 永遠不覆蓋已存在的 Step Definition
執行前必須先掃描 `${STEP_DEFINITIONS_DIR}/`，只生成缺少的步驟。

### R2: 使用 Behave 原生語法
- 使用 `from behave import given, when, then`
- 不使用 `parsers.parse()`（Behave 原生支援）
- 不使用 fixtures 參數

### R3: 函數簽名規則
- 第一個參數必須是 `context`
- 後接從 pattern 解析的參數
- 不包含任何 fixture 參數

### R4: 只輸出樣板
不生成任何程式碼，只生成裝飾器、簽名、TODO 註解和 `pass`。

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

### R10: 註冊新 Step Definition 到 `__init__.py`

若專案的 `${STEP_DEFINITIONS_DIR}/__init__.py` 使用**顯式匯入**來註冊 Step Definition（而非 Behave 自動發現），則每個新建的 Step Definition 檔案**必須**加入該檔案的對應分類區塊中。

**檢查流程**：
1. 讀取 `${STEP_DEFINITIONS_DIR}/__init__.py`
2. 若檔案中包含 `from .xxx import yyy` 的匯入模式，代表此專案使用顯式匯入
3. 將每個新建的檔案加入對應的 import 區塊：
   - `aggregate_given/` → `# Aggregate Given` 區塊
   - `commands/` → `# Commands` 區塊
   - `query/` → `# Query` 區塊
   - `readmodel_then/` → `# ReadModel Then` 區塊
   - `aggregate_then/` → `# Aggregate Then` 區塊
   - `common_then/` → `# Common Then` 區塊

**範例**：
```python
# 若新建了 ${STEP_DEFINITIONS_DIR}/query/query_website_by_name.py
# 則在 __init__.py 的 # Query 區塊中加入：
from .query import query_website_by_name
```

**注意**：若 `${STEP_DEFINITIONS_DIR}/__init__.py` 不存在或為空（專案使用 Behave 自動發現），則跳過此步驟。

---

**文件建立日期**：2025-01-20
**文件版本**：E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + FastAPI + SQLAlchemy + Testcontainers
