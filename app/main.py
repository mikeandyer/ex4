"""FastAPI 主應用程式入口 - Chapter04 課程平台。"""

import re

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.core.config import get_settings
from app.api import router as api_router

settings = get_settings()

app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_PREFIX}/openapi.json",
    docs_url=f"{settings.API_V1_PREFIX}/docs",
    redoc_url=f"{settings.API_V1_PREFIX}/redoc",
)

# CORS 設定
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # 開發環境允許所有來源
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Middleware：攔截 /domains/ 相關的「缺少 ID」請求
# 當 step definitions 發送 /api/v1/domains//xxx 時（雙斜線，表示缺少 domain_id），
# FastAPI 的路由無法匹配，返回 404。此 middleware 攔截這些請求並返回適當的 400 錯誤。
_EMPTY_DOMAIN_ID_RE = re.compile(
    r"^/api/v1/domains//(verify-dns|check-dns|link|unlink|relink|"
    r"link-progress|unlink-progress|relink-progress)$"
)


@app.middleware("http")
async def handle_empty_domain_id(request: Request, call_next):
    path = request.url.path
    if _EMPTY_DOMAIN_ID_RE.match(path):
        return JSONResponse(
            status_code=400,
            content={
                "success": False,
                "error": {"code": "VALIDATION_ERROR", "message": "domain_id is required"},
            },
        )
    # GET /api/v1/domains/ (trailing slash, no domain_id for get-domain)
    if path == "/api/v1/domains/" and request.method == "GET":
        return JSONResponse(
            status_code=400,
            content={
                "success": False,
                "error": {"code": "VALIDATION_ERROR", "message": "domain_id is required"},
            },
        )
    return await call_next(request)


# 註冊 API 路由
app.include_router(api_router, prefix=settings.API_V1_PREFIX)


@app.get("/health")
def health_check():
    """健康檢查端點。"""
    return {"status": "healthy", "project": settings.PROJECT_NAME}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
