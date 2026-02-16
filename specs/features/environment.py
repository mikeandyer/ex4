"""Behave 環境設定 - E2E Testing with Testcontainers + PostgreSQL。

此檔案管理 E2E 測試的整個生命週期（統一 User-Actor + System-Actor）：
- before_all: 啟動 PostgreSQL 容器、執行 Alembic migrations
- before_scenario: 初始化 context（DB Session、HTTP Client、Repos、Fakes、EventCollector、Services）
- after_scenario: 清理資料（Truncate tables）、清空事件
- after_all: 關閉容器

完整啟動與請求流程（必須按照這個順序）：

    ══════════════════════════════════════════════════════════════
    第零階段：觸發（開發者在終端機執行）
    ══════════════════════════════════════════════════════════════

    開發者在終端機執行: behave
            │
            ▼
    Behave 框架啟動
        │   自動尋找 specs/features/environment.py（這個檔案）
        │   自動尋找 specs/features/steps/ 底下的所有 Step Definitions
        │   自動尋找 specs/features/*.feature 測試劇本

    ══════════════════════════════════════════════════════════════
    第一階段：啟動（Behave 呼叫這個檔案）
    ══════════════════════════════════════════════════════════════

    Behave 框架
        │   自動呼叫 environment.py（這個檔案）的 before_all()
            │
            ▼
    environment.py (before_all)（這個檔案）
        │
        ├── 1. 啟動 PostgreSQL Docker 容器（testcontainers 自動管理 Docker）
        │
        ├── 2. create_engine(connection_url)     ← 建立 Engine（= 餐廳大門）
        │       Engine 負責管理連線池，整個程式只需要一個
        │
        ├── 3. sessionmaker(bind=_engine)        ← 建立 Session Factory（= 帶位員）
        │       記住要用哪個 Engine，之後每次呼叫就產生新的 Session
        │
        │       這個 sessionmaker（帶位員）只建立 1 個，但被兩邊共用：
        │
        │       sessionmaker（同一個帶位員）
        │             │
        │             ├──▶ environment.py 自己留一份（全域變數 _SessionLocal）
        │             │       └── before_scenario() 用它建立 Session → context.db_session
        │             │
        │             └──▶ deps.py 也拿到同一份（透過下面的 set_session_factory 傳過去）
        │                     └── get_db() 用它建立 Session → 給 FastAPI API 端點用
        │
        │       兩邊用的是同一個帶位員，所以都連到同一個 PostgreSQL 測試容器
        │
        └── 4. set_session_factory(factory)      ← 把帶位員寄放在 deps.py
                    │
                    │   就像把鑰匙寄放在朋友家：
                    │   environment.py 把 _SessionLocal（帶位員）交給 deps.py（朋友）保管
                    │   之後不管什麼時候 FastAPI 呼叫 deps.py 的 get_db()，
                    │   deps.py 都能用這帶位員（_SessionLocal）建立新的 DB Session
                    │
                    │   為什麼這樣能修改 deps.py 的變數？
                    │   因為 Python 的模組在記憶體中只有一份（像牆上的白板）：
                    │
                    │   呼叫前：deps.py 白板上寫著 _SessionLocal = None
                    │   呼叫後：deps.py 白板被改成 _SessionLocal = factory ✅
                    │   之後 FastAPI 來看白板（呼叫 get_db()），讀到的就是 factory
                    │
                    ▼
              deps.py 的 _SessionLocal 變數被設定好了，準備就緒
              （之後 get_db() 每次被呼叫時，就用它來建立 Session = 開始一次用餐）

    Behave 框架（每個 Scenario 前）
        │   自動呼叫 environment.py（這個檔案）的 before_scenario()
            │
            ▼
    environment.py (before_scenario)（這個檔案）
        │
        ├── 建立 context.db_session = _SessionLocal() ← 帶位員帶你入座（建立新的 Session = 開始用餐）
        ├── 建立 context.api_client = TestClient(app)  ← HTTP 測試客戶端（不是 uvicorn！）
        │       正式環境：uvicorn 啟動真正的伺服器 → 瀏覽器透過網路連線 → FastAPI
        │       測試環境：TestClient 直接在記憶體中呼叫 FastAPI（不啟動伺服器、不經過網路、不佔 port）
        │       所以測試快很多，唯一真正啟動的外部東西是 PostgreSQL Docker 容器
        │
        └── 建立 context.jwt_helper = JwtHelper()     ← jwt_helper.py 在這裡被建立

    ══════════════════════════════════════════════════════════════
    context 是什麼？誰建立的？為什麼 step function 可以用？
    ══════════════════════════════════════════════════════════════

    context 不是我們建立的，是 Behave 框架自己建立並自動傳給我們的。
    整個流程如下：

    Behave 框架（自動做的事）：
    │
    ├── 1. Behave 自己建立一個 context 物件
    │      context = behave.runner.Context()    ← Behave 建立的，不是你建立的
    │
    ├── 2. 呼叫 environment.py 時，自動傳入這個 context
    │      before_scenario(context, scenario)   ← Behave 傳給你的
    │          │
    │          │  你在這裡只是「往 context 上面放東西」：
    │          │  context.db_session = ...      （放入 DB 連線工具）
    │          │  context.api_client = ...      （放入 HTTP 請求工具）
    │          │  context.jwt_helper = ...      （放入 JWT 產生工具）
    │          │  就像往書包裡放東西
    │
    └── 3. 呼叫 step function 時，也自動傳入「同一個」context
           step_impl(context, user_name, ...)   ← Behave 傳給你的（同一個書包）
               │
               │  你在這裡從 context 上面拿東西：
               │  db = context.db_session        （從書包拿出 DB 連線工具）
               │  就像從書包裡拿東西來用

    所以 context 就像一個「書包」：
    - environment.py（before_scenario）= 媽媽在出門前把東西放進書包
    - step function = 小孩到學校後，從書包裡拿東西出來用
    - 書包（context）是 Behave 準備的，不是媽媽也不是小孩建立的

    重要：context 這個名字是 Behave 框架的慣例，就像 Python 的 self 一樣。
    技術上可以改名（例如改叫 abc），但沒有人會這樣做。
    step function 的第一個參數永遠會收到 Behave 傳來的同一個 context 物件。

    ══════════════════════════════════════════════════════════════
    TestClient 是什麼？Behave 怎麼呼叫 FastAPI？
    ══════════════════════════════════════════════════════════════

    當你在 terminal 執行 `behave` 時，Behave 並不會啟動一個真正的伺服器。
    TestClient 只是把 FastAPI 的 app「包裝」起來，在記憶體中直接呼叫，
    不啟動伺服器、不佔 port、不經過網路。

    對比兩種情況：

    正式環境（真的啟動伺服器）：
        uvicorn app.main:app --port 8000     ← 啟動真正的伺服器
            │
            │  佔用 port 8000
            │  等待網路連線
            │
        瀏覽器 → http://localhost:8000/api/v1/websites → 經過網路 → FastAPI 處理
                                                          ↑
                                                       速度較慢（要經過網路）

    測試環境（TestClient，不啟動伺服器）：
        TestClient(app)                      ← 不啟動伺服器，只是包裝 app
            │
            │  不佔 port
            │  不經過網路
            │  在記憶體中直接呼叫
            │
        step definition → context.api_client.post("/api/v1/websites")
                              → 直接在記憶體中呼叫 → FastAPI 處理
                                                      ↑
                                                   速度很快（不經過網路）

    完整流程：

    1. 你在 terminal 執行: behave
           │
    2. Behave 呼叫 environment.py 的 before_scenario()
           │
           ├── context.api_client = TestClient(app)
           │       把 FastAPI 的 app 包裝起來（不啟動伺服器）
           │
    3. Behave 執行 step definition
           │
           ├── context.api_client.post("/api/v1/websites", ...)
           │       │
           │       │  看起來像是在發 HTTP 請求
           │       │  但其實是在記憶體中直接呼叫 FastAPI
           │       │  FastAPI 收到後照常處理（Depends、商業邏輯、DB 操作）
           │       │
           │       ▼
           │   FastAPI 處理完畢，回傳 Response
           │       │
           │       ▼
           ├── context.last_response = response
           │       step definition 拿到 response，存起來給 Then 驗證

    所以整個測試過程中，唯一真正啟動的外部東西是 PostgreSQL Docker 容器（testcontainers）。
    FastAPI 沒有真的啟動伺服器，只是被 TestClient 在記憶體中直接呼叫。

    ══════════════════════════════════════════════════════════════
    第二階段：處理請求（每個測試步驟執行時）
    ══════════════════════════════════════════════════════════════

    Behave 框架
        │   讀取 .feature 檔案中的步驟
        │   找到對應的 Step Definition
            │
            ▼
    BDD Step Definitions（如 create_website_named.py）
        │   呼叫 context.jwt_helper.generate_token(user_id)
            │
            ▼
    jwt_helper.py (generate_token)
        │   用 config.py 的 JWT_SECRET_KEY 和 JWT_ALGORITHM 產生 JWT token
        │   把 user_id 放進 token 的 payload（"sub" 欄位）
        │   回傳 token 字串給 Step Definition
            │
            ▼
    Step Definition 發送 HTTP Request
        │   用 context.api_client.post() 發送請求
        │   把 token 放進 Header: Authorization: Bearer <token>
            │
            ▼
    FastAPI 框架
        │   收到 Request，找到對應的 API 端點（websites.py）
        │   看到端點參數有 Depends()，自動呼叫依賴函式
            │
            ▼
    deps.py (get_current_user_id) ← FastAPI 透過 Depends() 自動呼叫
        │   用 config.py 的 JWT_SECRET_KEY 和 JWT_ALGORITHM 驗證 token
        │   從 token 的 payload 取出 user_id
            │
            ▼
    deps.py (get_db) ← FastAPI 透過 Depends() 自動呼叫
        │   用第一階段設定好的 _SessionLocal 建立資料庫 session
            │
            ▼
    websites.py ← FastAPI 自動呼叫（拿到 user_id 和 db 後執行商業邏輯）

    注意：jwt_helper.py 和 deps.py 使用的是同一組 config.py 設定值，
    所以 jwt_helper.py 產生的 token，deps.py 一定能正確驗證。

    ══════════════════════════════════════════════════════════════
    各檔案的角色與呼叫關係
    ══════════════════════════════════════════════════════════════

    檔案                                    角色                              被誰呼叫
    ─────────────────────────────────────────────────────────────────────────────────────
    app/core/config.py                      設定中心（JWT 密鑰、DB URL）      被其他檔案 import 使用
    specs/features/environment.py（這個檔案） 啟動測試環境                      Behave 框架自動呼叫
    app/core/deps.py                        依賴注入（get_db、驗證 token）    FastAPI 透過 Depends() 自動呼叫
    specs/features/helpers/jwt_helper.py    工具類別，產生 JWT token           Step Definitions 手動呼叫
    specs/features/steps/（測試步驟）        執行測試邏輯，發送 HTTP 請求      Behave 框架自動呼叫
    app/api/websites.py                     API 端點，執行商業邏輯            FastAPI 收到 Request 自動呼叫
"""

# os: 用來操作環境變數（如設定 DATABASE_URL）和取得檔案路徑
import os
# sys: 用來修改 Python 的模組搜尋路徑（sys.path），讓 import 能找到專案的檔案
import sys
# SimpleNamespace: 輕量級的容器物件，可以用 . 語法存取屬性（如 context.repos.website）
# 比 dict 更直覺：context.repos.website 而不是 context["repos"]["website"]
from types import SimpleNamespace

# ══════════════════════════════════════════════════════════════
# Python Path 設定（讓 import 能找到專案的檔案）
# ══════════════════════════════════════════════════════════════
# 問題：這個檔案在 specs/features/ 底下，但我們需要 import app/ 底下的模組
# 解決：手動把專案根目錄加入 sys.path，這樣 Python 就能找到 app/ 底下的檔案
#
# 路徑計算過程：
#   __file__         = .../specs/features/environment.py
#   abspath          = /完整路徑/specs/features/environment.py
#   dirname(↑)       = /完整路徑/specs/features/
#   dirname(↑)       = /完整路徑/specs/
#   dirname(↑)       = /完整路徑/              ← 這就是專案根目錄
project_root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# 只有在專案根目錄還不在 sys.path 中時才加入，避免重複
if project_root not in sys.path:
    # insert(0, ...) 把路徑加到最前面，確保我們的模組優先被找到
    sys.path.insert(0, project_root)

# 同樣的問題：我們需要 from helpers.jwt_helper import JwtHelper
# 但 helpers/ 在 specs/features/helpers/，Python 預設找不到
# 解決：把 specs/features/ 也加入 sys.path
#
# 路徑計算過程：
#   __file__         = .../specs/features/environment.py
#   abspath          = /完整路徑/specs/features/environment.py
#   dirname(↑)       = /完整路徑/specs/features/    ← 加入這個目錄
_features_dir = os.path.dirname(os.path.abspath(__file__))
if _features_dir not in sys.path:
    sys.path.insert(0, _features_dir)

# ══════════════════════════════════════════════════════════════
# 全域變數（整個測試 session 共用，在 before_all 中初始化）
# ══════════════════════════════════════════════════════════════
#
# ── SQLAlchemy 的 Engine vs Session（餐廳比喻）──
#
# Engine（引擎）= 餐廳的大門 + 排隊系統
# ├── 知道餐廳在哪裡（connection URL）
# ├── 管理多少人可以同時進去（connection pool，連線池）
# ├── 整個應用程式只需要一個
# └── 自己不會幫你點餐，只負責讓你進門
#
# Session（會話）= 一次用餐體驗
# ├── 進門後坐下來（從 Engine 取得一條 connection）
# ├── 點餐、加點、改單（query、insert、update）
# ├── 結帳（commit）或取消（rollback）
# └── 離開餐廳（close），把座位還給別人
#
# sessionmaker（工廠函式）= 帶位員
# ├── 記住了要用哪個 Engine（bind=_engine）
# └── 每次呼叫 _SessionLocal() 就從 Engine 的連線池拿一條連線，建立新的 Session
#
# 完整關係：
#   Engine（1 個）→ sessionmaker（1 個）→ Session（很多個，用完就丟）
#     大門              帶位員              每次用餐
#
# 對應到這個檔案的程式碼：
#   before_all()      → _engine = create_engine(...)    ← 建立「大門」，只做一次
#                     → _SessionLocal = sessionmaker(...)← 建立「帶位員」
#   before_scenario() → session = _SessionLocal()       ← 帶位員帶你入座，開始用餐
#   after_scenario()  → session.rollback()              ← 取消這次的點餐（測試資料不保留）
#                     → session.close()                 ← 離開餐廳，座位還回去
#   after_all()       → _engine.dispose()               ← 關閉整間餐廳
#
# PostgreSQL Docker 容器物件，用於在測試結束時關閉容器
_postgres_container = None
# SQLAlchemy Engine：資料庫連線引擎，管理與 PostgreSQL 的實際連線（= 餐廳大門）
_engine = None
# SQLAlchemy SessionLocal：Session 工廠函式，每次呼叫 _SessionLocal() 會建立一個新的 DB Session（= 帶位員）
# 這個變數會透過 set_session_factory() 傳給 deps.py，讓 API 端點也能用同一個工廠建立 session
_SessionLocal = None
# Adapter Strategy：管理外部服務的生命週期（Fake 或 Real Adapter）
_adapter_strategy = None


def before_all(context):
    """啟動 PostgreSQL 容器（整個測試 session 只啟動一次）。

    Behave 框架在所有測試開始前自動呼叫這個函式。
    context 是 Behave 提供的共享物件，可以在不同的 hook 和 step 之間傳遞資料。

    這個函式負責的工作（對應流程圖的第一階段）：
    1. 啟動 PostgreSQL Docker 容器（用 testcontainers 套件）
    2. 取得容器的連線 URL
    3. 建立 SQLAlchemy Engine（連線到容器中的 PostgreSQL）
    4. 執行 Alembic migrations（建立資料表結構）
    5. 建立 Session Factory（sessionmaker）
    6. 把 Session Factory 交給 deps.py 保管（set_session_factory）
    """
    # global 讓我們可以修改模組層級的變數（不加的話 Python 會以為是區域變數）
    global _postgres_container, _engine, _SessionLocal

    # ── Import（在函式內 import，避免在模組載入時就需要這些套件）──
    # PostgresContainer: testcontainers 套件提供的 PostgreSQL Docker 容器管理器
    # 它會自動下載 PostgreSQL 映像、啟動容器、提供連線資訊，測試結束後自動清理
    from testcontainers.postgres import PostgresContainer
    # create_engine: SQLAlchemy 的核心函式，用連線 URL 建立資料庫引擎
    # Engine 負責管理底層的資料庫連線池（connection pool）
    from sqlalchemy import create_engine
    # sessionmaker: SQLAlchemy 的 Session 工廠建立器
    # 呼叫 sessionmaker(bind=engine) 會回傳一個「工廠函式」
    # 之後每次呼叫這個工廠函式就會產生一個新的 DB Session
    from sqlalchemy.orm import sessionmaker

    # ══════════════════════════════════════════════════════════════
    # 步驟 1：啟動 PostgreSQL Docker 容器
    # ══════════════════════════════════════════════════════════════
    # 建立一個 PostgreSQL 容器的設定物件
    # image: 使用 PostgreSQL 15 版本的 Docker 映像
    # username/password: 容器內 PostgreSQL 的登入帳密
    # dbname: 容器內要建立的測試資料庫名稱
    _postgres_container = PostgresContainer(
        image="postgres:15",
        username="postgres",
        password="postgres",
        dbname="chapter04_test",
    )
    # 實際啟動 Docker 容器（這一步會花幾秒鐘，等 PostgreSQL 完全啟動後才回傳）
    _postgres_container.start()

    # ══════════════════════════════════════════════════════════════
    # 步驟 2：取得容器的連線 URL
    # ══════════════════════════════════════════════════════════════
    # get_connection_url() 回傳格式：postgresql+psycopg2://postgres:postgres@localhost:隨機port/chapter04_test
    # testcontainers 會自動分配一個隨機的 port，避免與其他服務衝突
    connection_url = _postgres_container.get_connection_url()
    # testcontainers 預設使用 psycopg2 驅動，但我們的專案使用新版的 psycopg（第三版）
    # 所以要把 URL 中的 "psycopg2" 替換成 "psycopg"
    connection_url = connection_url.replace("psycopg2", "psycopg")

    # ══════════════════════════════════════════════════════════════
    # 步驟 3：設定環境變數 + 建立 SQLAlchemy Engine
    # ══════════════════════════════════════════════════════════════
    # 把連線 URL 設定為環境變數，讓 Alembic 和其他需要 DATABASE_URL 的地方能讀到
    # 這會覆蓋 .env 檔案中的 DATABASE_URL，確保測試時連的是測試容器而不是本地資料庫
    os.environ["DATABASE_URL"] = connection_url

    # 用連線 URL 建立 SQLAlchemy Engine
    # Engine 是 SQLAlchemy 的核心，負責：
    #   1. 管理資料庫連線池（不用每次查詢都重新連線）
    #   2. 把 Python 的 SQL 操作翻譯成 PostgreSQL 能懂的語法
    _engine = create_engine(connection_url)

    # ══════════════════════════════════════════════════════════════
    # 步驟 4：執行 Alembic Migrations（建立資料表結構）
    # ══════════════════════════════════════════════════════════════
    # Alembic 是 SQLAlchemy 的資料庫版本管理工具
    # 它可以自動建立、修改資料表結構（像 Git 管理程式碼一樣管理 DB schema）
    # Config: 讀取 alembic.ini 設定檔
    from alembic.config import Config
    # command: 提供 Alembic 的操作指令（如 upgrade、downgrade）
    from alembic import command
    # paths: 從 config.py 取得專案的路徑設定（如 ALEMBIC_INI 的位置）
    from app.core.config import paths

    # 載入 alembic.ini 設定檔（裡面記錄了 migration 檔案的位置等資訊）
    alembic_cfg = Config(str(paths.ALEMBIC_INI))
    # 覆蓋 alembic.ini 中的資料庫連線 URL，確保 migration 執行在測試容器上
    alembic_cfg.set_main_option("sqlalchemy.url", connection_url)
    # 執行所有 migration，把資料庫結構升級到最新版本（"head" = 最新版）
    # 這會建立所有資料表（如 websites、website_logs 等）
    #
    # 📌 這一行的完整執行流程：
    #    command.upgrade(alembic_cfg, "head")
    #    → Alembic 讀取 alembic_cfg 裡的網址（testcontainers 的網址）
    #    → 載入 alembic/env.py
    #    → env.py 的 get_url() 也會讀到環境變數 DATABASE_URL（同一個網址）
    #    → 在那個空的測試容器裡建立所有資料表
    #
    # 📌 不用 Alembic 也可以建表嗎？可以！用 SQLAlchemy 原生的方式：
    #    Base.metadata.create_all(bind=_engine)
    #    這一行就能根據所有 Model 定義，直接在資料庫建立所有表
    #    但差別是：
    #    - create_all()：只能「從零建立」，不能做欄位修改、表重新命名等
    #    - Alembic：能做「漸進式變更」，像 git 一樣記錄每次的結構改動
    #    所以正式專案通常用 Alembic，簡單測試或 prototype 才用 create_all()
    command.upgrade(alembic_cfg, "head")

    # ══════════════════════════════════════════════════════════════
    # 步驟 5：建立 Session Factory
    # ══════════════════════════════════════════════════════════════
    # sessionmaker(bind=_engine) 回傳一個「工廠函式」（= 帶位員）
    # 之後每次呼叫 _SessionLocal() 就會產生一個新的 DB Session（= 一次用餐）
    # 每個 Session 代表一次「對話」，可以執行多個 SQL 查詢，最後 commit 或 rollback
    #
    # 這個 _SessionLocal 會被兩個地方使用（同一個帶位員服務兩邊）：
    #   1. environment.py 自己 → before_scenario() 用它建立 context.db_session（給測試直接操作 DB）
    #   2. deps.py           → get_db() 用它建立 Session（給 FastAPI API 端點操作 DB）
    # 兩邊用的是同一個 sessionmaker，所以都連到同一個 PostgreSQL 測試容器
    _SessionLocal = sessionmaker(bind=_engine)

    # ══════════════════════════════════════════════════════════════
    # 步驟 6：把 Session Factory 交給 deps.py 保管
    # ══════════════════════════════════════════════════════════════
    # deps.py 的 get_db() 需要用 Session Factory 來建立 DB Session
    # 但 deps.py 自己不知道要連到哪個資料庫（它不負責啟動容器）
    # 所以我們在這裡把 Factory 傳過去，讓 deps.py 的 get_db() 能正常運作
    #
    # 為什麼 import 後呼叫函式就能修改 deps.py 的變數？
    # ─────────────────────────────────────────────────
    # Python 的模組在記憶體中只有一份（像牆上的白板）。
    # 不管誰 import 它，大家看到的都是同一份。
    #
    #   deps.py 模組（記憶體中唯一一份）
    #   ┌─────────────────────────────────┐
    #   │  _SessionLocal = None           │  ← 白板上原本寫的是 None
    #   │  def set_session_factory(): ... │  ← 這個函式能擦掉舊的、寫上新的
    #   │  def get_db(): ...              │  ← 這個函式會讀白板上的內容
    #   └─────────────────────────────────┘
    #
    #   environment.py 呼叫 set_session_factory(_SessionLocal) 後：
    #   ┌─────────────────────────────────┐
    #   │  _SessionLocal = factory ✅      │  ← 白板被改了！
    #   │  def get_db(): ...              │  ← 之後讀到的就是 factory，不再是 None
    #   └─────────────────────────────────┘
    #
    from app.core.deps import set_session_factory
    # 呼叫 deps.py 的 set_session_factory()，把 _SessionLocal 存到 deps.py 的全域變數中
    set_session_factory(_SessionLocal)

    # ══════════════════════════════════════════════════════════════
    # 步驟 7：選擇 Adapter Strategy（Fake 或 Real Adapter）
    # ══════════════════════════════════════════════════════════════
    # Strategy Pattern：if/else 只出現在這裡，其餘透過多態呼叫
    global _adapter_strategy
    if os.environ.get("USE_REAL_ADAPTERS") == "1":
        from helpers.real_adapter_strategy import RealAdapterStrategy
        _adapter_strategy = RealAdapterStrategy()
    else:
        from helpers.fake_adapter_strategy import FakeAdapterStrategy
        _adapter_strategy = FakeAdapterStrategy()
    _adapter_strategy.setup()


def before_scenario(context, scenario):
    """每個 Scenario 執行前初始化。

    Behave 框架在每個 Scenario 開始前自動呼叫這個函式。
    context: Behave 的共享物件，Step Definitions 可以透過 context 取得這裡準備好的東西
    scenario: 當前要執行的 Scenario 物件（包含名稱、標籤等資訊）

    這個函式負責為每個 Scenario 準備乾淨的測試環境：
    - 基礎狀態歸零（清除上一個 Scenario 的殘留資料）
    - 建立 DB Session（讓 Step Definitions 可以直接操作資料庫）
    - 建立 HTTP Client（讓 User-Actor 測試可以發送 API 請求）
    - 建立 JWT Helper（讓測試可以產生認證 token）
    - 建立 Repositories、Services（讓 System-Actor 測試可以直接呼叫商業邏輯）
    """

    # ══════════════════════════════════════════════════════════════
    # 基礎狀態歸零（確保每個 Scenario 從乾淨的狀態開始）
    # ══════════════════════════════════════════════════════════════
    # 這些變數用來在 Step Definitions 之間傳遞資料
    # 例如：When 步驟發送 API 請求 → 把 response 存在 context.last_response
    #       Then 步驟檢查結果 → 從 context.last_response 讀取
    context.last_error = None       # 最後一次發生的錯誤
    context.last_response = None    # 最後一次 API 請求的 HTTP 回應
    context.last_result = None      # 最後一次操作的結果
    context.query_result = None     # 最後一次查詢的結果
    context.ids = {}                # 儲存測試中建立的物件 ID（如 website_id）
    context.memo = {}               # 通用的備忘錄，Step 之間可以暫存任意資料

    # ══════════════════════════════════════════════════════════════
    # DB Session（用 before_all 建立的 Session Factory 產生新的 Session）
    # ══════════════════════════════════════════════════════════════
    # _SessionLocal() 呼叫 Session Factory，產生一個新的資料庫連線 Session
    # 這個 Session 會在 after_scenario 中被 rollback 並關閉
    # assert 告訴 Pylance：「我保證 _SessionLocal 不是 None」（因為 before_all 已經設定好了）
    assert _SessionLocal is not None
    context.db_session = _SessionLocal()

    # ══════════════════════════════════════════════════════════════
    # User-Actor 測試工具：HTTP Client + JWT Helper
    # ══════════════════════════════════════════════════════════════
    # User-Actor 測試模擬「使用者透過 API 操作系統」的情境
    # 需要 HTTP Client 發送請求，需要 JWT Helper 產生認證 token

    # TestClient: FastAPI 提供的測試用 HTTP 客戶端
    # 它不需要真正啟動伺服器，而是直接在記憶體中呼叫 FastAPI 的路由
    #
    # ── TestClient vs uvicorn（測試環境 vs 正式環境）──
    #
    # 正式環境：
    #   uvicorn app.main:app → 啟動真正的 HTTP 伺服器（監聽 port 8000）
    #   瀏覽器/Postman → 網路 → uvicorn → FastAPI
    #
    # 測試環境（這裡）：
    #   TestClient(app) → 沒有啟動伺服器，沒有監聽任何 port
    #   api_client.post() → 直接在記憶體中呼叫 FastAPI（不經過網路、不經過 uvicorn）
    #
    # 好處：測試快很多（不用啟動伺服器、不經過網路、不佔用 port）
    # 唯一真正啟動的外部東西是 PostgreSQL Docker 容器（需要真的 DB 來測試 SQL）
    #
    # app: FastAPI 應用程式的實例（從 app/main.py 載入）
    try:
        from fastapi.testclient import TestClient
        from app.main import app
        # 建立 TestClient，之後 Step Definitions 可以用 context.api_client.post() 發送請求
        context.api_client = TestClient(app)
    except Exception:
        # 如果載入失敗（例如缺少相關套件），設為 None
        # System-Actor 測試不需要 HTTP Client，所以不影響那些測試
        context.api_client = None

    # JwtHelper: 從 jwt_helper.py 載入的 JWT Token 產生器
    # 用來產生有效的 JWT Token，模擬已認證的用戶
    try:
        from helpers.jwt_helper import JwtHelper
        # 建立 JwtHelper 實例，它會自動從 config.py 讀取 JWT_SECRET_KEY 等設定
        # 之後 Step Definitions 可以用 context.jwt_helper.generate_token(user_id) 產生 token
        context.jwt_helper = JwtHelper()
    except Exception:
        # 如果載入失敗，設為 None（System-Actor 測試不需要）
        context.jwt_helper = None

    # ══════════════════════════════════════════════════════════════
    # System-Actor 測試工具：EventCollector（事件收集器）
    # ══════════════════════════════════════════════════════════════
    # System-Actor 測試模擬「系統內部的商業邏輯」，不經過 HTTP
    # EventCollector 用來收集 Domain Events（領域事件），方便測試驗證事件是否正確觸發
    from helpers.in_memory_event_collector import InMemoryEventCollector
    # 建立一個記憶體版的事件收集器（測試用，不寫入真實的 message queue）
    context.event_collector = InMemoryEventCollector()
    # 取得事件列表的參考，方便 Step Definitions 直接存取
    context.domain_events = context.event_collector.get_events()

    # ══════════════════════════════════════════════════════════════
    # Repositories（資料存取層，負責與資料庫互動）
    # ══════════════════════════════════════════════════════════════
    from app.repositories.website_repository import WebsiteRepository
    from app.repositories.website_log_repository import WebsiteLogRepository
    from app.repositories.subscription_repository import SubscriptionRepository
    from app.repositories.domain_repository import DomainRepository

    # 用 SimpleNamespace 包裝，讓 Step Definitions 可以用 context.repos.website 存取
    # 每個 Repository 都需要一個 DB Session 來執行 SQL 查詢
    context.repos = SimpleNamespace(
        website=WebsiteRepository(context.db_session),       # Website 資料表的存取器
        website_log=WebsiteLogRepository(context.db_session), # WebsiteLog 資料表的存取器
        subscription=SubscriptionRepository(context.db_session),  # Subscription 資料表的存取器
        domain=DomainRepository(context.db_session),         # Domain 資料表的存取器
    )

    # ══════════════════════════════════════════════════════════════
    # System-Actor 測試工具：外部服務（Strategy Pattern 委派）
    # ══════════════════════════════════════════════════════════════
    # 由 AdapterStrategy 決定建立 Fake 或 Real Adapter
    # Fake 模式（預設）：全部使用 Fake 物件
    # Real Adapter 模式（USE_REAL_ADAPTERS=1）：MySQL + Docker 使用真實實作
    context.external = _adapter_strategy.create_externals()

    # ══════════════════════════════════════════════════════════════
    # Billing 測試工具：Stripe Port（由 AdapterStrategy 提供）
    # ══════════════════════════════════════════════════════════════
    # Stripe Port 也透過 AdapterStrategy 統一管理，
    # 同時注入到 deps.py 供 FastAPI API 端點使用
    context.fake_stripe = context.external.stripe

    from app.core.deps import set_stripe_port
    set_stripe_port(context.external.stripe)

    # ══════════════════════════════════════════════════════════════
    # System-Actor 測試工具：Domain Services（商業邏輯服務）
    # ══════════════════════════════════════════════════════════════
    # 這些 Service 封裝了商業邏輯，System-Actor 測試可以直接呼叫
    # 每個 Service 需要注入 Repository 和外部服務依賴
    from app.services.create_website.start_deployment_service import (
        StartDeploymentService,
    )
    from app.services.create_website.provision_infrastructure_service import (
        ProvisionInfrastructureService,
    )
    from app.services.create_website.install_wordpress_service import (
        InstallWordPressService,
    )
    from app.services.create_website.configure_wordpress_service import (
        ConfigureWordPressService,
    )
    from app.services.create_website.configure_dns_service import (
        ConfigureDNSService,
    )
    from app.services.create_website.handle_deployment_failure_service import (
        HandleDeploymentFailureService,
    )
    from app.services.create_website.deployment_pipeline import (
        DeploymentPipeline,
    )
    from app.services.create_website.install_wordpress.create_database_service import (
        CreateDatabaseService,
    )
    from app.services.create_website.install_wordpress.deploy_wordpress_container_service import (
        DeployWordPressContainerService,
    )
    from app.services.create_website.install_wordpress.verify_installation_service import (
        VerifyInstallationService,
    )
    from app.services.create_website.configure_dns.create_dns_record_service import (
        CreateDNSRecordService,
    )
    from app.services.create_website.configure_dns.register_subdomain_route_service import (
        RegisterSubdomainRouteService,
    )
    from app.services.create_website.configure_dns.verify_dns_access_service import (
        VerifyDNSAccessService,
    )
    from app.services.create_website.install_wordpress_pipeline import (
        InstallWordPressPipeline,
    )
    from app.services.create_website.configure_dns_pipeline import (
        ConfigureDNSPipeline,
    )
    context.services = SimpleNamespace(
        start_deployment=StartDeploymentService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
        ),
        provision_infrastructure=ProvisionInfrastructureService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            infrastructure_port=context.external.infrastructure,
            event_collector=context.event_collector,
        ),
        install_wordpress=InstallWordPressService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            wordpress_port=context.external.wordpress,
            infrastructure_port=context.external.infrastructure,
            event_collector=context.event_collector,
        ),
        configure_wordpress=ConfigureWordPressService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            wordpress_port=context.external.wordpress,
            event_collector=context.event_collector,
        ),
        configure_dns=ConfigureDNSService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            dns_port=context.external.dns,
            wordpress_port=context.external.wordpress,
            event_collector=context.event_collector,
        ),
        handle_deployment_failure=HandleDeploymentFailureService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            event_collector=context.event_collector,
        ),
        # InstallWordPress 子系統 Services
        create_database=CreateDatabaseService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            mysql_port=context.external.mysql,
        ),
        deploy_wordpress_container=DeployWordPressContainerService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            mysql_port=context.external.mysql,
            docker_port=context.external.docker,
        ),
        verify_installation=VerifyInstallationService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            docker_port=context.external.docker,
        ),
        # ConfigureDNS 子系統 Services
        create_dns_record=CreateDNSRecordService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            dns_port=context.external.dns,
        ),
        register_subdomain_route=RegisterSubdomainRouteService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            nginx_port=context.external.nginx,
        ),
        verify_dns_access=VerifyDNSAccessService(
            website_repo=context.repos.website,
            website_log_repo=context.repos.website_log,
            http_health_check_port=context.external.http_health_check,
        ),
    )

    # Orchestrator Pipeline（串接既有 Domain Services）
    context.services.deployment_pipeline = DeploymentPipeline(
        start_deployment=context.services.start_deployment,
        provision_infrastructure=context.services.provision_infrastructure,
        install_wordpress=context.services.install_wordpress,
        configure_wordpress=context.services.configure_wordpress,
        configure_dns=context.services.configure_dns,
        handle_deployment_failure=context.services.handle_deployment_failure,
    )

    # Sub-Pipelines（串接既有 Domain Services 的子管線）
    context.services.install_wordpress_pipeline = InstallWordPressPipeline(
        create_database=context.services.create_database,
        deploy_wordpress_container=context.services.deploy_wordpress_container,
        verify_installation=context.services.verify_installation,
    )
    context.services.configure_dns_pipeline = ConfigureDNSPipeline(
        create_dns_record=context.services.create_dns_record,
        register_subdomain_route=context.services.register_subdomain_route,
        verify_dns_access=context.services.verify_dns_access,
    )


def after_scenario(context, scenario):
    """每個 Scenario 執行後清理。

    Behave 框架在每個 Scenario 結束後自動呼叫這個函式。
    目的是讓每個 Scenario 的資料互相獨立，不會影響彼此。

    清理內容：
    1. Rollback 未提交的 DB 變更（避免髒資料殘留）
    2. Truncate 所有資料表（刪除所有測試資料，但保留表結構）
    3. 關閉 DB Session（釋放資料庫連線）
    4. 清空事件收集器
    5. 重設 context 狀態變數
    """
    # inspect: SQLAlchemy 的反射工具，可以查詢資料庫有哪些 tables
    # text: 用來寫原生 SQL 語句（SQLAlchemy 需要用 text() 包裝純 SQL 字串）
    from sqlalchemy import inspect, text

    # ══════════════════════════════════════════════════════════════
    # 步驟 0：清理 Real Adapter 資源（Strategy Pattern 委派）
    # ══════════════════════════════════════════════════════════════
    # Real Adapter 模式：先清理 Docker 容器再清理 MySQL 資料庫
    # Fake 模式：無操作
    if _adapter_strategy and hasattr(context, 'external'):
        _adapter_strategy.cleanup_scenario(context.external)

    # ══════════════════════════════════════════════════════════════
    # 步驟 1：Rollback 未提交的變更
    # ══════════════════════════════════════════════════════════════
    # 如果 Scenario 中有未 commit 的資料庫操作，全部撤銷
    # 這確保不會有「半完成」的操作殘留在資料庫中
    context.db_session.rollback()

    # ══════════════════════════════════════════════════════════════
    # 步驟 2：Truncate 所有資料表（清空測試資料）
    # ══════════════════════════════════════════════════════════════
    # assert 告訴 Pylance：「我保證 _engine 不是 None」（因為 before_all 已經設定好了）
    assert _engine is not None
    # 用 inspect 查詢資料庫中所有的資料表名稱
    inspector = inspect(_engine)
    tables = inspector.get_table_names()
    # _engine.begin() 開啟一個新的資料庫交易（transaction）
    # 用 with 語法確保交易結束時自動 commit
    with _engine.begin() as connection:
        for table in tables:
            # 跳過 alembic_version 表（這是 Alembic 記錄 migration 版本的表，不能清除）
            if table != 'alembic_version':
                # TRUNCATE TABLE: 快速刪除表中所有資料（比 DELETE 快很多）
                # CASCADE: 如果其他表有外鍵關聯到這個表，也一併清除（避免外鍵約束錯誤）
                connection.execute(text(f"TRUNCATE TABLE {table} CASCADE"))

    # ══════════════════════════════════════════════════════════════
    # 步驟 3：關閉 DB Session（釋放資料庫連線回到連線池）
    # ══════════════════════════════════════════════════════════════
    context.db_session.close()

    # ══════════════════════════════════════════════════════════════
    # 步驟 4：清空事件收集器
    # ══════════════════════════════════════════════════════════════
    # hasattr 檢查 context 是否有 event_collector 屬性（避免某些 Scenario 沒有建立它時報錯）
    if hasattr(context, 'event_collector'):
        # 清空所有已收集的 Domain Events，讓下一個 Scenario 從空的事件列表開始
        context.event_collector.clear()

    # ══════════════════════════════════════════════════════════════
    # 步驟 5：重設 context 狀態變數（和 before_scenario 開頭的設定對應）
    # ══════════════════════════════════════════════════════════════
    context.last_error = None
    context.last_response = None
    context.last_result = None
    context.query_result = None
    # .clear() 清空 dict 但保留同一個物件參考（和 = {} 不同，= {} 會建立新物件）
    context.ids.clear()
    context.memo.clear()

    # 清空共享 DNS 狀態（測試用的傳播率和供應商資訊）
    from app.core.dns_state import clear as clear_dns_state
    clear_dns_state()


def after_all(context):
    """關閉 PostgreSQL 容器（整個測試 session 結束後執行）。

    Behave 框架在所有測試結束後自動呼叫這個函式。
    負責清理 before_all 中建立的資源：
    1. 關閉 SQLAlchemy Engine（釋放所有資料庫連線）
    2. 停止 PostgreSQL Docker 容器（釋放系統資源）
    """
    # global 讓我們可以存取模組層級的變數
    global _postgres_container, _engine

    # 清理 Adapter Strategy 資源（如 MySQL Testcontainer）
    if _adapter_strategy:
        _adapter_strategy.teardown()

    # 先關閉 Engine（釋放所有資料庫連線回到連線池，然後關閉連線池）
    # dispose() 會關閉所有底層的資料庫連線，確保沒有連線殘留
    if _engine:
        _engine.dispose()
    # 再停止 Docker 容器（這會完全刪除測試用的 PostgreSQL 容器）
    # stop() 會執行 docker stop 和 docker rm，清除容器和它的所有資料
    if _postgres_container:
        _postgres_container.stop()
