"""JWT Token 生成器 - 測試專用。

這個檔案提供 JwtHelper 類別，用於在 E2E 測試中產生有效的 JWT Token，
讓測試步驟（Step Definitions）可以模擬已認證的用戶發送 API 請求。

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
        ├── 1. 啟動 PostgreSQL Docker 容器
        ├── 2. create_engine(connection_url)     ← 建立資料庫引擎
        ├── 3. sessionmaker(bind=_engine)        ← 建立 session factory
        └── 4. set_session_factory(factory)      ← 手動呼叫 deps.py 的函式，交給它保管
                    │
                    ▼
              deps.py 的 _SessionLocal 變數被設定好了，準備就緒

    Behave 框架（每個 Scenario 前）
        │   自動呼叫 environment.py 的 before_scenario()
            │
            ▼
    environment.py (before_scenario)
        │
        ├── 建立 context.db_session              ← 資料庫連線
        ├── 建立 context.api_client              ← HTTP 測試客戶端
        └── 建立 context.jwt_helper = JwtHelper() ← 這個檔案在這裡被建立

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
    jwt_helper.py (generate_token)（這個檔案）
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

    注意：jwt_helper.py（這個檔案）和 deps.py 使用的是同一組 config.py 設定值，
    所以這個檔案產生的 token，deps.py 一定能正確驗證。

    ══════════════════════════════════════════════════════════════
    各檔案的角色與呼叫關係
    ══════════════════════════════════════════════════════════════

    檔案                                    角色                              被誰呼叫
    ─────────────────────────────────────────────────────────────────────────────────────
    app/core/config.py                      設定中心（JWT 密鑰、DB URL）      被其他檔案 import 使用
    specs/features/environment.py           啟動測試環境                      Behave 框架自動呼叫
    app/core/deps.py                        依賴注入（get_db、驗證 token）    FastAPI 透過 Depends() 自動呼叫
    specs/features/helpers/jwt_helper.py（這個檔案） 工具類別，產生 JWT token  Step Definitions 手動呼叫
    specs/features/steps/（測試步驟）        執行測試邏輯，發送 HTTP 請求      Behave 框架自動呼叫
    app/api/websites.py                     API 端點，執行商業邏輯            FastAPI 收到 Request 自動呼叫
"""

# datetime: 取得當前時間；timedelta: 計算時間差（用於設定 token 過期時間）
# timezone: 指定時區（使用 UTC 取代已棄用的 utcnow()）
from datetime import datetime, timedelta, timezone
# Optional: 讓參數可以接受 None 值
from typing import Optional

# PyJWT 套件，負責 JWT token 的編碼（encode）與解碼（decode）
# type: ignore 是因為 PyJWT 沒有提供型別定義檔（type stubs），strict 模式會報錯
import jwt  # type: ignore[import-untyped]

# 從專案設定檔（app/core/config.py）讀取 JWT 相關配置
# 這個 import 是必要的，因為 JwtHelper 需要從 config 取得三個關鍵設定值：
#   1. JWT_SECRET_KEY：簽名用的密鑰，沒有它就無法產生 signature，也就無法組成完整的 JWT token
#   2. JWT_ALGORITHM：簽名演算法（如 HS256），沒有它就不知道要用什麼方式加密
#   3. JWT_EXPIRE_HOURS：過期時間，沒有它就不知道 token 要多久後失效
# 如果 app/core/config.py 不存在或缺少以上設定，這個 JwtHelper 將無法正常運作
from app.core.config import get_settings


class JwtHelper:
    """JWT Token 生成器（測試專用）。

    用於在 E2E 測試中生成有效的 JWT Token，
    模擬已認證的用戶進行 API 請求。

    Usage:
        ```python
        jwt_helper = JwtHelper()
        token = jwt_helper.generate_token(user_id="user-123")

        response = api_client.post(
            "/api/v1/some-endpoint",
            headers={"Authorization": f"Bearer {token}"},
            json={...}
        )
        ```
    """

    def __init__(self, secret_key: Optional[str] = None) -> None:
        """初始化 JWT Helper。

        Args:
            secret_key: JWT 密鑰。如果未提供，使用設定中的密鑰。
        """
        # 載入專案設定，取得 JWT 相關的配置值
        settings = get_settings()
        # 用於生成 JWT 第三部分（signature），確保 token 不被篡改
        self.secret_key = secret_key or settings.JWT_SECRET_KEY
        # 簽名演算法（如 HS256），決定 signature 的加密方式
        self.algorithm = settings.JWT_ALGORITHM
        # Token 過期時間（小時），用於設定 payload 中的 exp claim
        self.expire_hours = settings.JWT_EXPIRE_HOURS

    def generate_token(
        self,
        user_id: str,
        extra_claims: Optional[dict[str, object]] = None,
        expire_hours: Optional[int] = None
    ) -> str:
        """生成 JWT Token。

        Args:
            user_id: 用戶 ID（會放在 'sub' claim 中，自動轉換為字串）
            extra_claims: 額外的 claims（可選）
            expire_hours: 過期時間（小時）。如果未提供，使用預設值。

        Returns:
            JWT Token 字串
        """
        # 計算 token 的過期時間 = 現在時間 + 指定的小時數
        expire = datetime.now(timezone.utc) + timedelta(
            hours=expire_hours or self.expire_hours
        )

        # 組裝 JWT 的第二部分（payload），包含要攜帶的資料
        payload: dict[str, object] = {
            "sub": str(user_id),  # subject：標識這個 token 屬於哪個用戶
            "exp": expire,        # expiration：token 何時過期
            "iat": datetime.now(timezone.utc),  # issued at：token 何時發出
        }

        # 如果有額外的自訂資料，合併到 payload 中
        if extra_claims:
            payload.update(extra_claims)

        # 將 payload + secret_key + algorithm 組合，產生完整的 JWT token
        # 回傳格式：header.payload.signature（三段以 . 分隔的字串）
        return jwt.encode(payload, self.secret_key, algorithm=self.algorithm)

    def decode_token(self, token: str) -> dict[str, object]:
        """解碼 JWT Token（用於測試驗證）。

        Args:
            token: JWT Token 字串

        Returns:
            解碼後的 payload

        Raises:
            jwt.ExpiredSignatureError: Token 已過期
            jwt.InvalidTokenError: Token 無效
        """
        # 用同樣的 secret_key 和 algorithm 驗證並解碼 token
        # 會自動檢查 signature 是否正確、token 是否過期
        return jwt.decode(token, self.secret_key, algorithms=[self.algorithm])
