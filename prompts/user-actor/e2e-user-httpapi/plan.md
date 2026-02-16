# Chapter04 E2E + BDD 升級計劃

## 目標

將 Chapter04 從「單元測試 + Behave (BDD)」升級為「E2E 測試 + 後端 (Alembic, Testcontainers) + Behave (BDD)」。

## 現狀分析

### Chapter04 現有架構（Unit Test + BDD）

```
chapter04/
├── app/
│   ├── models/              # Aggregate 類別（純 Python，非 ORM）
│   ├── repositories/        # Fake Repository（dict-based）
│   ├── services/            # Business Logic Services
│   └── exceptions.py
├── tests/
│   └── features/            # Behave BDD（單元測試）
│       ├── *.dsl.feature    # Gherkin 特性檔案
│       ├── environment.py   # Behave hooks（初始化 Fake repos）
│       └── steps/           # Step Definitions
├── specs/
│   └── erm.dbml             # Schema SSOT
└── prompts/
    └── ut/                  # 單元測試 prompts
```

**技術特色**：
- 資料庫：Fake Repository（dict-based，非 ORM）
- 測試方式：直接呼叫 Service，無 HTTP
- 認證：無
- 隔離機制：`before_scenario` 重新初始化

### Chapter03 E2E 架構（參考）

```
chapter03/exercises/wsa-課程平台/
├── app/
│   ├── models/              # SQLAlchemy ORM Models
│   ├── schemas/             # Pydantic Schemas
│   ├── api/                 # FastAPI API endpoints
│   └── core/                # config, deps, security
├── tests/
│   └── e2e/
│       ├── conftest.py      # pytest fixtures（Testcontainers + PostgreSQL）
│       ├── helpers/
│       │   └── jwt_helper.py
│       └── test_*.py        # pytest 測試
├── alembic/
│   └── versions/            # 資料庫遷移
└── specs/
```

**技術特色**：
- 資料庫：真實 PostgreSQL（Testcontainers）
- 測試方式：HTTP API 端點（TestClient）
- 認證：JWT Token
- 隔離機制：TRUNCATE tables（每測試後）

---

## 升級策略

### 核心決策

| 決策項目 | 選擇 | 理由 |
|---------|------|-----|
| 測試框架 | **純 Behave** | 保持與 Chapter04 UT 一致，維護學習連貫性 |
| Prompts 結構 | **沿用 Chapter03 E2E** | 00-資料表分析 → 01-樣板 → 02-紅燈 → 03-綠燈 → 04-重構 |
| Schema 管理 | **DBML → SQLAlchemy → Alembic** | 與 Chapter03 一致的一致性檢查流程 |
| 現有程式碼 | **共存** | UT 和 E2E 並存，分別在 `tests/features/`（UT）和 `specs/features/`（E2E） |

### Package Structure 差異說明

**基本相同**：
- `app/models/` - ORM Models（需從純 Python 升級為 SQLAlchemy）
- `app/repositories/` - Repositories（需從 Fake 升級為 SQLAlchemy）
- `app/services/` - Services（無變化）
- `specs/erm.dbml` - Schema SSOT（無變化）

**E2E 需要新增**：
```
chapter04/
├── alembic/                      # [新增] 資料庫遷移
│   ├── env.py
│   └── versions/
├── alembic.ini                   # [新增] Alembic 設定檔（在專案根目錄）
├── app/
│   ├── core/                     # [新增] 共用核心
│   │   ├── config.py             # 路徑管理、設定
│   │   └── deps.py               # 依賴注入
│   ├── models/                   # [升級] SQLAlchemy ORM
│   ├── ports/                    # [新增] 介面定義
│   ├── repositories/             # [升級] SQLAlchemy-based
│   └── api/                      # [新增] FastAPI endpoints
├── tests/
│   └── features/                 # [保留] 單元測試 BDD
├── specs/
│   └── features/                 # [新增] E2E 測試 BDD
│       ├── *.feature
│       ├── environment.py        # 管理 Testcontainers + PostgreSQL
│       ├── helpers/              # JWT Helper 等測試輔助工具
│       └── steps/
└── docker-compose.yml            # [新增] 開發用 PostgreSQL
```

---

## Prompts 結構規劃

沿用 Chapter03 E2E 的結構，但適配 Behave：

```
prompts/user-actor/e2e-user-httpapi/
├── 00-Database-Migration-Analysis.md          # DBML → SQLAlchemy → Alembic 一致性檢查
├── 01-Feature-to-Step-Definition-Template.md  # Gherkin → Step Definition 樣板
├── 02-Red-Light.md                            # 實作 Step Definitions + SQLAlchemy Models
├── 03-Green-Light.md                          # 實作後端 API
├── 04-Refactoring.md                          # 程式碼優化
├── 架構決策文件.md                              # 技術棧選擇理由
└── handlers/
    ├── Aggregate-Given-Handler.md   # 使用 SQLAlchemy 寫入 DB
    ├── Aggregate-Then-Handler.md    # 使用 SQLAlchemy 查詢 DB
    ├── Command-Handler.md           # 調用 HTTP POST/PUT/DELETE API
    ├── Query-Handler.md             # 調用 HTTP GET API
    ├── ReadModel-Then-Handler.md    # 驗證 HTTP response.json()
    └── Success-Failure-Handler.md   # 驗證 HTTP status code
```

### 與 Chapter04 UT Prompts 的差異

| 面向 | UT (prompts/ut/) | E2E (prompts/user-actor/e2e-user-httpapi/) |
|------|-----------------|-------------------|
| 00 階段 | 無 | **新增** - DBML/ORM/Migration 一致性檢查 |
| 01 階段 | P01-Feature-to-Step-Definition-樣板.md | 01-Feature-to-Step-Definition-Template.md |
| 02 紅燈 | Service 拋 NotImplementedError | HTTP 404（API 未實作） |
| 03 綠燈 | 實作 Fake Repository + Service | 實作 API endpoints |
| Handlers | 呼叫 Service + 使用 Fake Repository | 呼叫 HTTP API + 使用 SQLAlchemy |

---

## E2E + Behave 技術架構

### environment.py 設計

將 pytest fixtures 的概念整合進 Behave hooks：

```python
# specs/features/environment.py

from types import SimpleNamespace
from testcontainers.postgres import PostgresContainer
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

# 全域變數（session scope）
_postgres_container = None
_engine = None
_SessionLocal = None

def before_all(context):
    """啟動 PostgreSQL 容器（整個測試 session 只啟動一次）"""
    global _postgres_container, _engine, _SessionLocal

    _postgres_container = PostgresContainer("postgres:15")
    _postgres_container.start()

    connection_url = _postgres_container.get_connection_url()
    _engine = create_engine(connection_url)

    # 執行 Alembic migrations
    from alembic.config import Config
    from alembic import command
    alembic_cfg = Config("alembic.ini")
    alembic_cfg.set_main_option("sqlalchemy.url", connection_url)
    command.upgrade(alembic_cfg, "head")

    _SessionLocal = sessionmaker(bind=_engine)

def before_scenario(context, scenario):
    """每個 Scenario 執行前初始化"""
    # 初始化狀態
    context.last_error = None
    context.last_response = None
    context.query_result = None
    context.ids = {}
    context.memo = {}

    # 初始化 DB Session
    context.db_session = _SessionLocal()

    # 初始化 HTTP Client（FastAPI TestClient）
    from fastapi.testclient import TestClient
    from app.main import app
    context.api_client = TestClient(app)

    # 初始化 JWT Helper
    from specs.features.helpers.jwt_helper import JwtHelper
    context.jwt_helper = JwtHelper()

    # 初始化 Repositories（使用真實 SQLAlchemy）
    context.repos = SimpleNamespace()
    # context.repos.lesson_progress = LessonProgressRepository(context.db_session)

    # 初始化 Services（如需要）
    context.services = SimpleNamespace()

def after_scenario(context, scenario):
    """每個 Scenario 執行後清理（Truncate tables）"""
    from sqlalchemy import inspect, text

    context.db_session.rollback()

    # Truncate 所有 tables
    inspector = inspect(_engine)
    tables = inspector.get_table_names()
    with _engine.begin() as connection:
        for table in tables:
            if table != 'alembic_version':
                connection.execute(text(f"TRUNCATE TABLE {table} CASCADE"))

    context.db_session.close()

    # 清理狀態
    context.last_error = None
    context.last_response = None
    context.query_result = None
    context.ids.clear()
    context.memo.clear()

def after_all(context):
    """關閉 PostgreSQL 容器"""
    global _postgres_container, _engine

    if _engine:
        _engine.dispose()
    if _postgres_container:
        _postgres_container.stop()
```

### Context 狀態對比

| 屬性 | UT (Fake) | E2E (真實 DB) |
|------|-----------|--------------|
| `context.last_error` | Exception 捕獲 | Exception 或 HTTP error |
| `context.last_response` | 無 | **新增** - HTTP Response |
| `context.query_result` | Service 回傳值 | HTTP response.json() |
| `context.ids` | 名稱 → ID 映射 | 名稱 → ID 映射 |
| `context.db_session` | 無 | **新增** - SQLAlchemy Session |
| `context.api_client` | 無 | **新增** - FastAPI TestClient |
| `context.jwt_helper` | 無 | **新增** - JWT Token 生成器 |
| `context.repos.*` | Fake Repository | SQLAlchemy Repository |

---

## 實作步驟

### Phase 1: 基礎設施建立

1. **建立 E2E 測試目錄結構**
   ```bash
   mkdir -p specs/features/steps
   mkdir -p specs/features/helpers
   ```

2. **建立 alembic 遷移環境**
   ```bash
   alembic init alembic
   ```

3. **建立 docker-compose.yml**（開發用 PostgreSQL）

4. **建立 app/core/ 核心模組**
   - `config.py` - 路徑管理
   - `deps.py` - 依賴注入

5. **建立 specs/features/environment.py**
   - 整合 Testcontainers + PostgreSQL
   - 整合 Alembic migrations
   - 整合 FastAPI TestClient

6. **建立 specs/features/helpers/jwt_helper.py**

### Phase 2: Prompts 撰寫

按照 Chapter03 E2E 的結構，適配 Behave：

1. **00-資料表及遷移分析.md** - 複製並微調
2. **01-Feature-to-Step-Definition-樣板.md** - 從 pytest 轉換為 Behave step definitions
3. **02-紅燈.md** - 調整為使用 Behave context + HTTP 404 失敗
4. **03-綠燈.md** - 實作 FastAPI endpoints
5. **04-重構.md** - 複製並微調
6. **handlers/** - 調整為使用 Behave context + HTTP API

### Phase 3: 範例 Feature 實作

選擇一個 Feature 作為範例（例如 `01-增加影片進度.dsl.feature`），完整走過整個 E2E 流程：

1. 執行 00-資料表及遷移分析
2. 生成 Step Definition 樣板
3. 實作紅燈（測試失敗：HTTP 404）
4. 實作綠燈（API 實作，測試通過）
5. 重構

---

## Handlers 差異對照表

### Given Handlers

| Handler | UT 版本 | E2E 版本 |
|---------|--------|---------|
| Aggregate-Given | `context.repos.*.save()` (Fake) | `context.db_session` + SQLAlchemy ORM |
| Command-Given | 呼叫 Service | 呼叫 HTTP POST API |

### When Handlers

| Handler | UT 版本 | E2E 版本 |
|---------|--------|---------|
| Command | `context.services.*.method()` | `context.api_client.post()` + JWT |
| Query | `context.services.*.method()` | `context.api_client.get()` + JWT |

### Then Handlers

| Handler | UT 版本 | E2E 版本 |
|---------|--------|---------|
| Success-Failure | `context.last_error is None` | `context.last_response.status_code in [200, 201, 204]` |
| Aggregate-Then | `context.repos.*.find()` | `context.db_session.query()` |
| ReadModel-Then | `context.query_result` | `context.last_response.json()` |

---

## 預期成果

完成後，Chapter04 將具備：

1. **完整的 AI x BDD + E2E 開發流程**
   - DBML → SQLAlchemy → Alembic 一致性檢查
   - Gherkin → Step Definition → 紅燈 → 綠燈 → 重構

2. **真實的測試環境**
   - PostgreSQL（Testcontainers）
   - HTTP API 測試（FastAPI TestClient）
   - JWT 認證

3. **可重複使用的 Prompts**
   - 學員可依循 prompts 完成任何 Feature 的 E2E 開發

4. **與 Unit Test 並存**
   - `tests/features/` - 快速的單元測試
   - `specs/features/` - 完整的 E2E 測試

---

## 文件版本

- **建立日期**：2025-01-20
- **版本**：1.0
- **狀態**：待實作
