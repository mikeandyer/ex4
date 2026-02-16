"""路徑管理與設定模組 - Chapter04 E2E Testing.

這個檔案是整個專案的「設定中心」，提供兩大功能：
1. Paths：集中管理所有資料夾路徑，其他檔案不需要自己拼路徑
2. Settings：集中管理所有設定值（DB URL、JWT 密鑰、API 前綴等）

完整啟動與請求流程（必須按照這個順序）：

    ══════════════════════════════════════════════════════════════
    第零階段：觸發（開發者在終端機執行）
    ══════════════════════════════════════════════════════════════

    開發者在終端機執行: behave
            │
            ▼
    Behave 框架啟動
        │   自動尋找 specs/features/environment.py
        │   自動尋找 specs/features/steps/ 底下的所有 Step Definitions
        │   自動尋找 specs/features/*.feature 測試劇本

    ══════════════════════════════════════════════════════════════
    第一階段：啟動（Behave 呼叫 environment.py）
    ══════════════════════════════════════════════════════════════

    Behave 框架
        │   自動呼叫 environment.py 的 before_all()
            │
            ▼
    environment.py (before_all)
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
        │   自動呼叫 environment.py 的 before_scenario()
            │
            ▼
    environment.py (before_scenario)
        │
        ├── 建立 context.db_session = _SessionLocal() ← 帶位員帶你入座（建立新的 Session = 開始用餐）
        ├── 建立 context.api_client = TestClient(app)  ← HTTP 測試客戶端（不是 uvicorn！）
        │       正式環境：uvicorn 啟動真正的伺服器 → 瀏覽器透過網路連線 → FastAPI
        │       測試環境：TestClient 直接在記憶體中呼叫 FastAPI（不啟動伺服器、不經過網路、不佔 port）
        │       所以測試快很多，唯一真正啟動的外部東西是 PostgreSQL Docker 容器
        │
        └── 建立 context.jwt_helper = JwtHelper()     ← jwt_helper.py 在這裡被建立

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
        │   用 config.py（這個檔案）的 JWT_SECRET_KEY 和 JWT_ALGORITHM 產生 JWT token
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
        │   用 config.py（這個檔案）的 JWT_SECRET_KEY 和 JWT_ALGORITHM 驗證 token
        │   從 token 的 payload 取出 user_id
            │
            ▼
    deps.py (get_db) ← FastAPI 透過 Depends() 自動呼叫
        │   用第一階段設定好的 _SessionLocal 建立資料庫 session
            │
            ▼
    websites.py ← FastAPI 自動呼叫（拿到 user_id 和 db 後執行商業邏輯）

    注意：jwt_helper.py 和 deps.py 使用的是同一組 config.py（這個檔案）設定值，
    所以 jwt_helper.py 產生的 token，deps.py 一定能正確驗證。

    ══════════════════════════════════════════════════════════════
    各檔案的角色與呼叫關係
    ══════════════════════════════════════════════════════════════

    檔案                                    角色                              被誰呼叫
    ─────────────────────────────────────────────────────────────────────────────────────
    app/core/config.py（這個檔案）           設定中心（JWT 密鑰、DB URL）      被其他檔案 import 使用
    specs/features/environment.py           啟動測試環境                      Behave 框架自動呼叫
    app/core/deps.py                        依賴注入（get_db、驗證 token）    FastAPI 透過 Depends() 自動呼叫
    specs/features/helpers/jwt_helper.py    工具類別，產生 JWT token           Step Definitions 手動呼叫
    specs/features/steps/（測試步驟）        執行測試邏輯，發送 HTTP 請求      Behave 框架自動呼叫
    app/api/websites.py                     API 端點，執行商業邏輯            FastAPI 收到 Request 自動呼叫
"""

# os: 用來讀取環境變數（如 DATABASE_URL、JWT_SECRET_KEY），讓設定值可以從外部覆蓋
import os
# dotenv: 從專案根目錄的 .env 檔案載入環境變數
# 這樣開發者不需要手動 export 環境變數，只要在 .env 檔案中設定即可
from dotenv import load_dotenv
# Path: 用來建立跨平台的檔案路徑，不用手動拼接字串（如 "/" 或 "\"）
from pathlib import Path
# lru_cache: 快取裝飾器，確保 get_settings() 只建立一次 Settings 實例（單例模式）
from functools import lru_cache

# 載入專案根目錄的 .env 檔案，將裡面的變數寫入環境變數
# 必須在 Settings 讀取 os.environ 之前執行，否則讀不到 .env 中的值
load_dotenv()


# 集中管理專案中所有資料夾的路徑，讓其他檔案不需要自己拼路徑
class Paths:
    """專案路徑管理。"""

    def __init__(self):
        # 專案根目錄（chapter04/）
        # __file__ 是這個 config.py 的位置（app/core/config.py）
        # .parent.parent.parent 往上跳三層：core → app → 專案根目錄
        # .resolve() 將相對路徑轉為絕對路徑
        self.ROOT = Path(__file__).parent.parent.parent.resolve()

        # 主要目錄：專案的四個頂層資料夾
        self.APP = self.ROOT / "app"          # 應用程式主要程式碼
        self.SPECS = self.ROOT / "specs"      # 規格文件（如 E2E 測試的 feature 檔案）
        self.ALEMBIC = self.ROOT / "alembic"  # 資料庫 migration 檔案

        # app 底下的子目錄：按職責分層的程式碼結構
        self.MODELS = self.APP / "models"              # 資料模型（ORM 定義）
        self.REPOSITORIES = self.APP / "repositories"  # 資料存取層（與資料庫互動）
        self.SERVICES = self.APP / "services"          # 商業邏輯層
        self.API = self.APP / "api"                    # API 路由與端點
        self.CORE = self.APP / "core"                  # 核心設定（就是這個檔案所在的資料夾）

        # 測試目錄（測試檔案放在 specs/ 底下，不是 tests/）
        self.FEATURES = self.SPECS / "features"        # 功能測試（BDD feature 檔案）
        self.E2E_FEATURES = self.SPECS / "features"    # E2E 端對端測試

        # 配置檔案
        self.ALEMBIC_INI = self.ROOT / "alembic.ini"   # Alembic migration 設定檔
        self.DBML = self.SPECS / "erm.dbml"            # 資料庫 ER Model 定義檔


# 集中管理應用程式的所有設定值（資料庫、JWT、API）
# 其他模組（如 jwt_helper.py）會透過 get_settings() 來取得這些設定
class Settings:
    """應用程式設定。"""

    def __init__(self):
        # === 資料庫設定 ===
        # 資料庫連線字串，格式：driver://user:password@host:port/dbname
        # 優先讀取環境變數 DATABASE_URL，如果沒設定則使用預設的本地開發用連線
        self.DATABASE_URL: str = os.environ.get(
            "DATABASE_URL",
            "postgresql+psycopg://postgres:postgres@localhost:5432/chapter04_dev"
        )

        # === JWT 設定（供 jwt_helper.py 等模組使用）===
        # JWT 簽名密鑰：用來產生與驗證 token 的 signature（第三部分）
        # 優先讀取環境變數，如果沒設定則使用預設的測試用密鑰（正式環境必須替換）
        self.JWT_SECRET_KEY: str = os.environ.get(
            "JWT_SECRET_KEY",
            "chapter04-test-secret-key-do-not-use-in-production"
        )
        # JWT 簽名演算法：HS256 = HMAC + SHA-256，是最常見的對稱式簽名方式
        self.JWT_ALGORITHM: str = "HS256"
        # JWT 過期時間：token 發出後幾小時會失效（超過時間後 decode 會拋出錯誤）
        self.JWT_EXPIRE_HOURS: int = 1

        # === API 設定 ===
        # API 路由前綴：所有 v1 版本的 API 端點都會加上這個前綴（如 /api/v1/users）
        self.API_V1_PREFIX: str = "/api/v1"
        # 專案名稱：用於顯示在 API 文件或日誌中
        self.PROJECT_NAME: str = "Chapter04 課程平台"
        # 除錯模式：開啟時會顯示更多錯誤資訊，正式環境應設為 false
        self.DEBUG: bool = os.environ.get("DEBUG", "true").lower() == "true"


# 建立 Paths 的全域實例，讓其他模組可以直接 import 使用
# 例如：from app.core.config import paths，然後用 paths.APP 取得 app 資料夾路徑
paths = Paths()


# @lru_cache() 確保這個函式只會執行一次，之後每次呼叫都回傳同一個 Settings 實例
# 這樣做的好處：所有模組拿到的都是同一份設定，不會重複建立物件
@lru_cache()
def get_settings() -> Settings:
    """取得設定單例。其他模組透過這個函式取得所有設定值。"""
    return Settings()
