"""Websites API Router.

這個檔案是 API 端點的實作，負責處理所有與 Website 相關的 HTTP 請求。
當 FastAPI 收到 Request 時，會自動呼叫這個檔案中對應的端點函式。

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
        └── 建立 context.jwt_helper = JwtHelper() ← jwt_helper.py 在這裡被建立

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
        │   收到 Request，找到對應的 API 端點（這個檔案）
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
    websites.py（這個檔案）← FastAPI 自動呼叫（拿到 user_id 和 db 後執行商業邏輯）

    注意：jwt_helper.py 和 deps.py 使用的是同一組 config.py 設定值，
    所以 jwt_helper.py 產生的 token，deps.py 一定能正確驗證。

    ══════════════════════════════════════════════════════════════
    各檔案的角色與呼叫關係
    ══════════════════════════════════════════════════════════════

    檔案                                    角色                              被誰呼叫
    ─────────────────────────────────────────────────────────────────────────────────────
    app/core/config.py                      設定中心（JWT 密鑰、DB URL）      被其他檔案 import 使用
    specs/features/environment.py           啟動測試環境                      Behave 框架自動呼叫
    app/core/deps.py                        依賴注入（get_db、驗證 token）    FastAPI 透過 Depends() 自動呼叫
    specs/features/helpers/jwt_helper.py    工具類別，產生 JWT token           Step Definitions 手動呼叫
    specs/features/steps/（測試步驟）        執行測試邏輯，發送 HTTP 請求      Behave 框架自動呼叫
    app/api/websites.py（這個檔案）          API 端點，執行商業邏輯            FastAPI 收到 Request 自動呼叫
"""

import logging
from datetime import datetime, timezone
from typing import Any, Optional

import jwt as pyjwt
# APIRouter: 用來建立一組相關的 API 端點（路由群組）
# Depends: FastAPI 的依賴注入機制（見下方 📌 說明）
# Header: 從 HTTP 請求的 header 中取得值（如 Authorization）
# Request: FastAPI 的請求物件，可以取得請求的 body、header 等
from fastapi import APIRouter, Depends, Header, Request
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.deps import get_db
from app.exceptions import BusinessError, InvalidArgumentError
from app.models.website import Website
from app.repositories.website_log_repository import WebsiteLogRepository
from app.repositories.website_repository import WebsiteRepository
from app.repositories.user_repository import UserRepository
from app.services.website_service import WebsiteService, VALID_INDUSTRIES

logger = logging.getLogger(__name__)

router = APIRouter()


def _error_response(status_code: int, code: str, message: str) -> JSONResponse:
    return JSONResponse(
        status_code=status_code,
        content={
            "success": False,
            "error": {"code": code, "message": message},
        },
    )


def _authenticate(
    authorization: Optional[str],
) -> tuple[str | None, JSONResponse | None]:
    """Extract user_id from Bearer token. Returns (user_id, error_response)."""
    if not authorization or not authorization.startswith("Bearer "):
        return None, _error_response(401, "UNAUTHORIZED", "authentication required")

    settings = get_settings()
    token = authorization.split(" ", 1)[1]
    try:
        payload = pyjwt.decode(
            token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM]
        )
        user_id = payload.get("sub")
        if user_id is None:
            return None, _error_response(401, "UNAUTHORIZED", "authentication required")
        return str(user_id), None
    except Exception:
        return None, _error_response(401, "UNAUTHORIZED", "authentication required")


# 📌 Depends() 是什麼？FastAPI 的「自動幫你準備東西」機制
#
#    沒有 Depends 的世界（你要自己做所有事）：
#    ─────────────────────────────────────
#    def list_websites():
#        db = _SessionLocal()          ← 你自己建立資料庫連線
#        try:
#            websites = db.query(...)   ← 用 db 做事
#            return websites
#        finally:
#            db.close()                ← 你自己記得關閉連線
#
#    有 Depends 的世界（FastAPI 自動幫你做）：
#    ─────────────────────────────────────
#    def list_websites(
#        db: Session = Depends(get_db),   ← 告訴 FastAPI：「幫我跑 get_db()，把結果放到 db」
#    ):
#        websites = db.query(...)          ← db 已經準備好了，直接用！
#        return websites                   ← 用完後 FastAPI 自動幫你關閉（get_db 的 finally）
#
#    流程：
#    客戶端發送 GET /api/v1/websites
#        │
#        ▼
#    FastAPI 看到參數有 Depends(get_db)
#        │
#        ▼
#    自動呼叫 deps.py 的 get_db()
#        │  → db = _SessionLocal()    ← 建立 DB Session
#        │  → yield db                ← 把 db 交出來
#        │
#        ▼
#    FastAPI 把 db 傳給 list_websites(db=剛剛建立的session)
#        │  → 你的程式碼用 db 做事
#        │
#        ▼
#    端點回傳結果後，FastAPI 回到 get_db() 的 finally
#        │  → db.close()              ← 自動清理
#
#    簡單來說，Depends() 就像餐廳的服務生：
#    沒有 Depends → 你自己去廚房拿盤子、自己洗盤子
#    有 Depends   → 服務生自動擺好盤子，吃完自動收走
@router.get("", response_model=None)
def list_websites(
    db: Session = Depends(get_db),          # ← FastAPI 自動呼叫 get_db()，把結果放到 db
    authorization: Optional[str] = Header(None),  # ← FastAPI 自動從 header 取出 Authorization 的值
) -> dict[str, Any] | JSONResponse:
    user_id, err = _authenticate(authorization)
    if err:
        return err
    assert user_id is not None

    logger.info("Listing websites: userId=%s", user_id)

    website_repo = WebsiteRepository(db)
    websites = website_repo.find_all_by_user_id(user_id)

    return {
        "success": True,
        "data": [
            {"id": w.id, "name": w.name, "status": w.status}
            for w in websites
        ],
    }


@router.post("")
async def create_website(
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    body = await request.json()

    user_id, err = _authenticate(authorization)
    if err:
        return err
    assert user_id is not None

    # 正規化 industry（enum-style → display-style）
    industry = body.get("industry")
    if industry and industry not in VALID_INDUSTRIES:
        industry_map = {v.upper().replace(" ", "_").replace("&", "AND"): v for v in VALID_INDUSTRIES}
        industry = industry_map.get(industry, industry)

    website_repo = WebsiteRepository(db)
    website_log_repo = WebsiteLogRepository(db)
    service = WebsiteService(UserRepository(db), website_repo)
    try:
        saved = service.create_website(
            user_id=user_id,
            name=body.get("name"),
            description=body.get("description"),
            industry=industry,
        )
    except InvalidArgumentError as e:
        return _error_response(400, "VALIDATION_ERROR", str(e))
    except BusinessError as e:
        return _error_response(e.status_code, "BUSINESS_ERROR", e.message)

    # 如果有部署參數，自動觸發部署流程
    cpu = body.get("cpu")
    if cpu is not None:
        from app.services.create_website.deployment_pipeline_service import DeploymentPipelineService
        from app.services.create_website.start_deployment_service import StartDeploymentService
        from app.services.create_website.provision_infrastructure_service import ProvisionInfrastructureService
        from app.services.create_website.install_wordpress_service import InstallWordPressService
        from app.services.create_website.configure_wordpress_service import ConfigureWordPressService
        from app.services.create_website.configure_dns_service import ConfigureDNSService
        from app.services.create_website.handle_deployment_failure_service import HandleDeploymentFailureService
        from helpers.fake_infrastructure import FakeInfrastructure
        from helpers.fake_wordpress import FakeWordPress
        from helpers.fake_dns import FakeDNS

        infra_port = FakeInfrastructure()
        wp_port = FakeWordPress()
        dns_port = FakeDNS()

        pipeline = DeploymentPipelineService(
            start_deployment=StartDeploymentService(website_repo, website_log_repo),
            provision_infrastructure=ProvisionInfrastructureService(
                website_repo, website_log_repo, infra_port,
            ),
            install_wordpress=InstallWordPressService(
                website_repo, website_log_repo, wp_port, infra_port,
            ),
            configure_wordpress=ConfigureWordPressService(
                website_repo, website_log_repo, wp_port,
            ),
            configure_dns=ConfigureDNSService(
                website_repo, website_log_repo, dns_port, wp_port,
            ),
            handle_deployment_failure=HandleDeploymentFailureService(
                website_repo, website_log_repo,
            ),
        )
        pipeline.execute(
            website_id=saved.id,
            cpu=int(cpu),
            memory=body.get("memory"),
            storage=body.get("storage"),
            infrastructure_type=body.get("infrastructureType"),
        )

    return JSONResponse(
        status_code=201,
        content={
            "success": True,
            "data": {
                "id": saved.id,
                "name": saved.name,
                "subdomain": saved.subdomain,
                "status": saved.status,
                "created_at": saved.created_at.isoformat() if saved.created_at else None,
            },
        },
    )


@router.get("/logs")
def get_logs_without_website_id(
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    _, err = _authenticate(authorization)
    if err:
        return err

    return _error_response(400, "WEBSITE_ID_REQUIRED", "websiteId is required")


def _find_authorized_website(
    db: Session, authorization: Optional[str], website_id: str,
) -> tuple[str | None, Website | None, JSONResponse | None]:
    """Authenticate user and find website with ownership check.

    Returns (user_id, website, error_response).
    """
    user_id, err = _authenticate(authorization)
    if err:
        return None, None, err

    website_repo = WebsiteRepository(db)
    website = website_repo.find_by_id(website_id)

    if not website:
        return None, None, _error_response(404, "NOT_FOUND", "not found")

    if website.user_id != user_id:
        return None, None, _error_response(403, "FORBIDDEN", "forbidden")

    return user_id, website, None


@router.get("/{website_id}", response_model=None)
def get_website(
    website_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    if not website_id or not website_id.strip():
        return _error_response(400, "WEBSITE_ID_REQUIRED", "websiteId is required")

    _, website, err = _find_authorized_website(db, authorization, website_id)
    if err:
        return err
    assert website is not None

    logger.info("Getting website: websiteId=%s", website_id)

    return {
        "success": True,
        "data": {
            "id": website.id,
            "name": website.name,
            "description": website.description,
            "industry": website.industry,
            "subdomain": website.subdomain,
            "status": website.status,
            "current_step": website.current_step,
            "progress_percentage": website.progress_percentage,
            "wordpress_url": website.wordpress_url,
            "wp_admin_url": website.wp_admin_url,
            "wp_admin_user": website.wp_admin_user,
            "wp_admin_password": website.wp_admin_password,
            "linked_domain": website.linked_domain,
            "error_message": website.error_message,
            "created_at": website.created_at.isoformat() if website.created_at else None,
            "deployment_started_at": website.deployment_started_at.isoformat() if website.deployment_started_at else None,
            "deployment_completed_at": website.deployment_completed_at.isoformat() if website.deployment_completed_at else None,
        },
    }


@router.get("/{website_id}/logs", response_model=None)
def get_website_logs(
    website_id: str,
    type: Optional[str] = None,
    limit: int = 50,
    offset: int = 0,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    _, _, err = _find_authorized_website(db, authorization, website_id)
    if err:
        return err

    log_repo = WebsiteLogRepository(db)
    logs, total = log_repo.find_filtered(website_id, log_type=type, limit=limit, offset=offset)

    return {
        "success": True,
        "data": {
            "logs": [
                {
                    "type": log.type.lower() if log.type else None,
                    "step": log.step,
                    "status": log.status.lower() if log.status else None,
                    "message": log.message,
                    "timestamp": log.timestamp.isoformat() if log.timestamp else None,
                }
                for log in logs
            ],
            "total": total,
            "limit": limit,
            "offset": offset,
        },
    }


@router.delete("")
async def delete_website_without_id(
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    _, err = _authenticate(authorization)
    if err:
        return err

    return _error_response(400, "WEBSITE_ID_REQUIRED", "websiteId is required")


@router.delete("/{website_id}")
async def permanently_delete_website(
    website_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    _, website, err = _find_authorized_website(db, authorization, website_id)
    if err:
        return err
    assert website is not None

    service = WebsiteService(
        UserRepository(db), WebsiteRepository(db), WebsiteLogRepository(db),
    )
    service.permanently_delete(website)

    deleted_at = datetime.now(timezone.utc).isoformat()

    return JSONResponse(
        status_code=200,
        content={
            "success": True,
            "data": {
                "website_id": website_id,
                "deleted_at": deleted_at,
            },
        },
    )
