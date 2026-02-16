"""API 路由註冊模組。

所有 API endpoints 都在此註冊到主 router。
"""

from fastapi import APIRouter

router = APIRouter()

# 在此註冊各個模組的路由
from app.api import websites, billing, domains
router.include_router(websites.router, prefix="/websites", tags=["Websites"])
router.include_router(billing.router, prefix="/billing", tags=["Billing"])
router.include_router(domains.router, prefix="/domains", tags=["Domains"])


@router.get("/")
def api_root():
    """API 根端點。"""
    return {"message": "Chapter04 課程平台 API", "version": "1.0.0"}
