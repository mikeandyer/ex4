"""依賴注入模組 - Chapter04 E2E Testing.

這個檔案提供 FastAPI 的依賴注入函式，讓 API 端點可以自動取得資料庫連線和用戶身份。
其他檔案不需要自己處理資料庫連線或 JWT 驗證，只要用 Depends() 就能自動取得。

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
        │             └──▶ deps.py（這個檔案）也拿到同一份（透過下面的 set_session_factory 傳過去）
        │                     └── get_db() 用它建立 Session → 給 FastAPI API 端點用
        │
        │       兩邊用的是同一個帶位員，所以都連到同一個 PostgreSQL 測試容器
        │
        └── 4. set_session_factory(factory)      ← 把帶位員寄放在 deps.py（這個檔案）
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
              deps.py（這個檔案）的 _SessionLocal 變數被設定好了，準備就緒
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
    deps.py (get_current_user_id)（這個檔案）← FastAPI 透過 Depends() 自動呼叫
        │   用 config.py 的 JWT_SECRET_KEY 和 JWT_ALGORITHM 驗證 token
        │   從 token 的 payload 取出 user_id
            │
            ▼
    deps.py (get_db)（這個檔案）← FastAPI 透過 Depends() 自動呼叫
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
    specs/features/environment.py           啟動測試環境                      Behave 框架自動呼叫
    app/core/deps.py（這個檔案）             依賴注入（get_db、驗證 token）    FastAPI 透過 Depends() 自動呼叫
    specs/features/helpers/jwt_helper.py    工具類別，產生 JWT token           Step Definitions 手動呼叫
    specs/features/steps/（測試步驟）        執行測試邏輯，發送 HTTP 請求      Behave 框架自動呼叫
    app/api/websites.py                     API 端點，執行商業邏輯            FastAPI 收到 Request 自動呼叫
"""

# Generator: 用來標註 get_db() 的回傳型別（yield 函式需要用 Generator 型別）
from typing import TYPE_CHECKING, Generator

if TYPE_CHECKING:
    from app.ports.stripe_port import StripePort

# Session: SQLAlchemy 的資料庫連線物件，用來執行 SQL 查詢
from sqlalchemy.orm import Session

# Depends: FastAPI 的依賴注入機制，讓端點自動取得所需的物件
# HTTPException: 當驗證失敗時拋出 HTTP 錯誤回應（如 401 Unauthorized）
# status: HTTP 狀態碼常數（如 HTTP_401_UNAUTHORIZED）
from fastapi import Depends, HTTPException, status

# HTTPBearer: 告訴 FastAPI 期望請求帶有 "Authorization: Bearer <token>" header
# HTTPAuthorizationCredentials: FastAPI 解析 header 後產生的容器物件，結構如下：
#   Client 送出:  Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
#                                  │            │
#   FastAPI 解析成:          .scheme="Bearer"   .credentials="eyJhbGciOiJIUzI1NiIs..."
#                                                │
#   程式碼使用:              token = credentials.credentials  ← 這就是你的 JWT token 字串
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

# PyJWT 套件，用來解碼和驗證 JWT token
import jwt

# 從 config.py 取得 JWT 設定（secret key、algorithm），用於驗證 token
from app.core.config import get_settings

# 全域變數：儲存資料庫 Session 的工廠函式
# 初始值為 None，必須由 set_session_factory() 設定後才能使用
# 測試時由 environment.py 設定測試用資料庫，正式環境由應用程式啟動時設定
_SessionLocal = None
_stripe_port = None

# 建立 HTTP Bearer Token 驗證方案
# 這會讓 FastAPI 自動從請求的 Authorization header 中提取 "Bearer <token>" 的 token 部分
security = HTTPBearer()


def set_session_factory(session_factory):
    """設定 Session Factory（由測試環境或應用程式初始化時呼叫）。

    session_factory 是由 SQLAlchemy 的 sessionmaker() 建立的，完整流程如下：

    1. environment.py 啟動一個 PostgreSQL 測試容器（Docker）
            │
            ▼
    2. create_engine(connection_url)          ← 建立資料庫引擎（連線到測試 DB）
            │
            ▼
    3. sessionmaker(bind=_engine)             ← 建立 session factory（綁定到這個引擎）
            │
            ▼
    4. set_session_factory(_SessionLocal)     ← 把 factory 交給 deps.py 保管（就是這個函式）
            │
            ▼
    5. 之後每次 get_db() 被呼叫時
            │
            ▼
    6. _SessionLocal()                        ← 用這個 factory 建立新的 session

    實際呼叫位置：specs/features/environment.py（第 70-71 行）
    """
    # global 關鍵字讓我們可以修改模組層級的 _SessionLocal 變數
    # 如果不加 global，Python 會以為這是一個區域變數，無法修改全域的那個
    global _SessionLocal
    _SessionLocal = session_factory


def get_db() -> Generator[Session, None, None]:
    """
    取得資料庫 Session。

    用於 FastAPI 依賴注入：
    ```python
    @app.get("/items")
    def read_items(db: Session = Depends(get_db)):
        ...
    ```
    """
    # 安全檢查：如果還沒呼叫 set_session_factory()，就直接報錯
    # 避免在沒有資料庫連線的情況下繼續執行
    if _SessionLocal is None:
        raise RuntimeError(
            "Database session factory not initialized. "
            "Call set_session_factory() first."
        )

    # 建立一個新的資料庫 session
    db = _SessionLocal()
    try:
        # yield 把 session 交給 API 端點使用
        # 端點用完後，程式會回到這裡繼續執行 finally 區塊
        yield db
    finally:
        # 不管端點成功或失敗，都一定要關閉 session，釋放資料庫連線
        db.close()


def get_current_user_id(
    credentials: HTTPAuthorizationCredentials = Depends(security)
) -> int:
    """
    從 JWT Token 中提取當前用戶 ID。
    
    用於 FastAPI 依賴注入：
    ```python
    @app.post("/items")
    def create_item(user_id: int = Depends(get_current_user_id)):
        ...
    ```
    
    Raises:
        HTTPException: Token 無效或已過期時拋出 401
    """
    # 取得 JWT 設定（secret key 和 algorithm）
    settings = get_settings()
    # 從 credentials 物件中取出實際的 token 字串
    token = credentials.credentials

    try:
        # 用 secret key 和 algorithm 解碼 token，同時驗證 signature 和過期時間
        payload = jwt.decode(
            token,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM]
        )
        # 從 payload 中取出 "sub"（subject）欄位，這是 jwt_helper.py 產生 token 時放入的 user_id
        user_id_str = payload.get("sub")
        # 如果 token 裡沒有 sub 欄位，代表這個 token 格式不正確
        if user_id_str is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="無效的認證憑證"
            )
        # sub 在 JWT 中是字串，這裡轉回 int 給 API 端點使用
        return int(user_id_str)
    except jwt.ExpiredSignatureError:
        # token 的 exp 時間已過，代表 token 過期了
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token 已過期"
        )
    except jwt.InvalidTokenError:
        # token 的 signature 驗證失敗，或 token 格式錯誤
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="無效的 Token"
        )
    except (ValueError, TypeError):
        # int() 轉換失敗，代表 sub 欄位不是有效的數字
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="無效的用戶 ID"
        )


def set_stripe_port(stripe_port: "StripePort"):
    """設定 Stripe Port（由測試環境或應用程式初始化時呼叫）。"""
    global _stripe_port
    _stripe_port = stripe_port


def get_stripe_port() -> "StripePort":
    """取得 Stripe Port。"""
    if _stripe_port is None:
        raise RuntimeError(
            "Stripe port not initialized. "
            "Call set_stripe_port() first."
        )
    return _stripe_port
