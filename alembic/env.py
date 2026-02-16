"""
Alembic 執行環境設定檔（alembic/env.py）

============================================================================
📌 這個檔案是什麼？
   Alembic 執行 migration 時，會先載入這個 env.py 來設定執行環境
   主要工作：
   1. 決定要連接哪個資料庫（開發用？還是測試用？）
   2. 載入所有 Model（讓 autogenerate 能偵測到表結構變更）
   3. 實際執行 migration（升級或降級資料庫結構）

📌 這個檔案在專案中的角色：

   alembic.ini ──→ env.py（你現在看的）──→ 資料庫
      │                │                      │
      │ 提供預設設定     │ 1. 決定用哪個網址      │ 執行 SQL
      │ （資料庫網址）    │ 2. 載入 Model         │ （CREATE TABLE 等）
      │                │ 3. 執行 migration      │
      │                │                      │
      │                └── 優先用環境變數        │
      │                    DATABASE_URL         │
      │                    （測試時由             │
      │                    testcontainers 設定） │
      └────────────────────────────────────────┘

📌 兩種執行模式：
   1. Online 模式（正常使用）：建立真正的資料庫連線，直接執行 SQL
   2. Offline 模式（產生 SQL 腳本）：不連接資料庫，只輸出 SQL 文字
      用途：先產生 SQL 腳本，之後再由 DBA 手動執行

📌 在測試中的流程：
   environment.py 的 before_all()
   → 步驟 4：呼叫 alembic.command.upgrade("head")
   → Alembic 載入這個 env.py
   → get_url() 讀到環境變數 DATABASE_URL（指向 testcontainers 的暫時資料庫）
   → run_migrations_online() 建立連線並執行所有 migration
   → 測試用的資料庫就有完整的表結構了

📌 完整的鏈條：Model → env.py → 資料庫（Model 是唯一的真相來源）

   app/models/（你定義的 Model）
       │
       │  例如：class Website(Base):
       │            id = Column(Integer, primary_key=True)
       │            name = Column(String)
       │            url = Column(String)
       │
       ▼
   env.py 第 74 行：from app.models import Base
       │
       │  這行把所有 Model 載入進來
       │  Base.metadata 就包含了所有表的結構資訊
       │
       ▼
   env.py 第 80 行：target_metadata = Base.metadata
       │
       │  告訴 Alembic「這些就是表的結構藍圖」
       │
       ▼
   run_migrations_online() 連接 testcontainers 的資料庫
       │
       │  執行 versions/ 裡的 migration 腳本
       │  migration 腳本的內容也是根據 Model 產生的
       │
       ▼
   空的測試容器 → 現在有完整的表結構了

   所以：
   - 你在 app/models/ 寫 Column(String) → 資料庫就會有一個 VARCHAR 欄位
   - 你在 Model 加一個新欄位 → 跑 alembic revision --autogenerate → 自動產生 migration 腳本
   - 測試時 env.py 載入這些 Model → 執行 migration → 測試容器的資料庫就跟 Model 定義一致

📌 env.py 在兩個不同時間點的角色（畫藍圖 vs 蓋房子）：

   時間點 1：開發時（你在寫程式的時候）
   ────────────────────────────────
   你修改了 Model（例如加了一個 email 欄位）
       │
       ▼
   你在終端機手動跑指令：
       alembic revision --autogenerate -m "add email column"
       │
       │  Alembic 做了什麼？
       │  1. 載入 env.py → 讀取 Base.metadata（你的 Model 定義）
       │  2. 連接開發資料庫（docker-compose 的那個）
       │  3. 比較「Model 定義」和「實際資料庫」的差異
       │  4. 自動產生一個 migration 檔案到 alembic/versions/
       │
       ▼
   alembic/versions/abc123_add_email_column.py（新的藍圖檔案）
       裡面寫著：ALTER TABLE websites ADD COLUMN email VARCHAR

   時間點 2：測試時（跑 behave 的時候）
   ────────────────────────────────
   environment.py 的 before_all()
       │
       ▼
   command.upgrade(alembic_cfg, "head")
       │
       │  Alembic 做了什麼？
       │  1. 載入 env.py → 讀取 DATABASE_URL（testcontainers 的網址）
       │  2. 連接測試容器的空資料庫
       │  3. 依序執行 alembic/versions/ 裡「所有」的 migration 檔案
       │  4. 測試容器就有完整的表結構了
       │
       ▼
   測試容器的資料庫現在有所有表（包括 email 欄位）

   總結：
   alembic revision --autogenerate = 畫藍圖的人（開發時，產生 migration 檔案）
   env.py + command.upgrade        = 蓋房子的工人（測試時，按照藍圖建表）
   兩個都需要 env.py，但用途不同：
   - revision --autogenerate 時：env.py 幫忙讀 Model 來「比較差異、產生藍圖」
   - upgrade("head") 時：env.py 幫忙連資料庫來「執行藍圖、建立表結構」
============================================================================
"""

# --- 標準函式庫 imports ---
import os       # 讀取環境變數（os.environ.get）
import sys      # 修改 Python 模組搜尋路徑（sys.path）
from logging.config import fileConfig  # Python 內建的 logging 模組，fileConfig 可以從 .ini 檔載入日誌設定

# --- SQLAlchemy imports ---
from sqlalchemy import engine_from_config  # 從設定字典建立資料庫引擎（Engine）
from sqlalchemy import pool                # 連線池設定

# --- Alembic imports ---
from alembic import context  # Alembic 的執行上下文，提供 migration 相關功能

# --- 把專案根目錄加到 Python 路徑 ---
# __file__ = 這個檔案的路徑（alembic/env.py）
# dirname(dirname(__file__)) = 往上兩層 = 專案根目錄
# 這樣才能 import app/ 裡的模組（例如 app.models）
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# --- 取得 Alembic 設定物件 ---
# 這個物件可以存取 alembic.ini 中的所有設定值
# 例如 config.get_main_option("sqlalchemy.url") 就能拿到資料庫網址
config = context.config

# --- 設定 Python 日誌系統 ---
# 讀取 alembic.ini 中的 [loggers]、[handlers]、[formatters] 等區段
# 來設定日誌輸出格式和等級
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

# --- 載入所有 Model ---
# 把 app/models/ 裡定義的所有資料表 Model import 進來
# 這樣 Base.metadata 就包含所有表的結構資訊
# autogenerate 功能需要這些資訊來偵測「Model 定義」和「實際資料庫」之間的差異
from app.models import Base

# --- 設定 target_metadata ---
# 告訴 Alembic 要用哪個 MetaData 物件來做 autogenerate
# Base.metadata 包含所有繼承自 Base 的 Model 的表結構
# Alembic 會比較這個 metadata 和實際資料庫，自動產生 migration
target_metadata = Base.metadata

# --- 其他自訂設定（目前未使用）---
# 可以從 alembic.ini 讀取自訂的設定值，例如：
# my_important_option = config.get_main_option("my_important_option")


def get_url() -> str:
    """
    取得資料庫連線網址。

    📌 優先順序：
       1. 先看環境變數 DATABASE_URL（測試時由 testcontainers 設定）
       2. 如果沒有環境變數，就用 alembic.ini 中的 sqlalchemy.url

    📌 為什麼這樣設計？
       - 開發時：不設環境變數 → 用 alembic.ini 的預設網址（localhost 的開發資料庫）
       - 測試時：environment.py 的 before_all() 會設定 DATABASE_URL
                → 指向 testcontainers 建立的暫時 PostgreSQL 容器
       - 部署時：在伺服器上設定 DATABASE_URL → 指向正式的資料庫
    """
    # 嘗試從環境變數讀取（測試和部署時使用）
    url = os.environ.get("DATABASE_URL")
    if url:
        return url
    # 沒有環境變數就用 alembic.ini 的設定（開發時使用）
    # assert 告訴 Pylance：這個值一定不是 None（因為 alembic.ini 一定有設定 sqlalchemy.url）
    url_from_config = config.get_main_option("sqlalchemy.url")
    assert url_from_config is not None
    return url_from_config


def run_migrations_offline() -> None:
    """
    以「離線模式」執行 migration。

    📌 離線模式是什麼？
       不建立真正的資料庫連線，只產生 SQL 文字輸出
       用途：先產生 SQL 腳本，交給 DBA 審查後再手動執行
       （在我們的專案中通常不會用到這個模式）

    📌 設定說明：
       - url：資料庫網址（只用來決定 SQL 方言，不會真的連線）
       - target_metadata：Model 的表結構資訊
       - literal_binds=True：把參數值直接嵌入 SQL（而不是用 ? 佔位符）
       - dialect_opts：SQL 方言選項，使用具名參數風格
    """
    url = get_url()
    context.configure(
        url=url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )

    # 在交易中執行所有 migration
    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online() -> None:
    """
    以「線上模式」執行 migration（正常使用的模式）。

    📌 線上模式是什麼？
       建立真正的資料庫連線，直接在資料庫上執行 SQL
       這是最常用的模式，無論是開發、測試還是部署都用這個

    📌 執行流程：
       1. 從 alembic.ini 讀取 [alembic] 區段的設定
       2. 用 get_url() 取得正確的資料庫網址（覆蓋原本的設定）
       3. 建立資料庫引擎（Engine）
          - poolclass=pool.NullPool：不使用連線池
            因為 migration 只需要一次性連線，不需要重複使用
       4. 建立連線並執行所有 migration
    """
    # 取得 alembic.ini 中 [alembic] 區段的所有設定（以字典形式）
    configuration = config.get_section(config.config_ini_section)
    # assert 告訴 Pylance：這個值一定不是 None（因為 alembic.ini 一定有 [alembic] 區段）
    assert configuration is not None
    # 用 get_url() 的結果覆蓋資料庫網址（這樣測試時就會用 testcontainers 的網址）
    configuration["sqlalchemy.url"] = get_url()

    # 從設定字典建立資料庫引擎
    # prefix="sqlalchemy." 表示設定中以 "sqlalchemy." 開頭的鍵會被處理
    # poolclass=pool.NullPool 表示不使用連線池（每次連線用完就關閉）
    connectable = engine_from_config(
        configuration,
        prefix="sqlalchemy.",
        poolclass=pool.NullPool,
    )

    # 用 with 語法自動管理連線的開啟和關閉
    with connectable.connect() as connection:
        # 把連線和 metadata 設定到 Alembic 的執行上下文
        context.configure(
            connection=connection,
            target_metadata=target_metadata
        )

        # 在交易中執行所有 migration（如果失敗會自動回滾）
        with context.begin_transaction():
            context.run_migrations()


# ============================================================================
# 主要執行邏輯
# ============================================================================
# 根據執行模式（離線/線上）呼叫對應的函式
# 通常都是線上模式（else 分支）
if context.is_offline_mode():
    run_migrations_offline()   # 離線模式：只產生 SQL 文字
else:
    run_migrations_online()    # 線上模式：真正連接資料庫執行（最常用）
