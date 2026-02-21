# 01 - Step Definition Template Patterns (FastAPI + Python + Behave)

## Behave 語法重點

### Import 與裝飾器

```python
from behave import given, when, then
```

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

## 掃描現有 Step Definitions 指令

```bash
# 列出所有現有的 Step Definition 檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.py"

# 或使用 grep 搜尋所有 @given, @when, @then 裝飾器
grep -r "@given\|@when\|@then" ${STEP_DEFINITIONS_DIR}/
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

## Decision Rules - Python 程式碼範例

### Rule 1: Given + Aggregate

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

### Rule 1: Given + Command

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

### Rule 2: When + Command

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

### Rule 2: When + Query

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

### Rule 3: Then 操作成功

```python
@then("操作成功")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_response.status_code
    """
    pass
```

### Rule 3: Then 操作失敗

```python
@then("操作失敗")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_response.status_code >= 400
    """
    pass
```

### Rule 3: Then + Aggregate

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

### Rule 3: Then + Read Model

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

## 專案結構

> 專案目錄結構請參閱：
> - **共用結構**：`prompts/shared/project-structure.core.md`
> - **FastAPI 特定結構**：`prompts/rules/tech-stacks/fastapi-python/project-structure.patterns.md`

## __init__.py 註冊範例

```python
# 若新建了 ${STEP_DEFINITIONS_DIR}/query/query_website_by_name.py
# 則在 __init__.py 的 # Query 區塊中加入：
from .query import query_website_by_name
```

---

**適用框架**：Python + Behave + FastAPI + SQLAlchemy + Testcontainers
