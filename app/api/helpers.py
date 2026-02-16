"""API 共用工具函式。"""

from typing import Optional

import jwt as pyjwt
from fastapi.responses import JSONResponse

from app.core.config import get_settings


def error_response(status_code: int, code: str, message: str) -> JSONResponse:
    """建立標準化的錯誤回應。"""
    return JSONResponse(
        status_code=status_code,
        content={"success": False, "error": {"code": code, "message": message}},
    )


def authenticate(
    authorization: Optional[str],
) -> tuple[str | None, JSONResponse | None]:
    """從 Bearer token 中提取 user_id。回傳 (user_id, error_response)。"""
    if not authorization or not authorization.startswith("Bearer "):
        return None, error_response(401, "UNAUTHORIZED", "authentication required")

    settings = get_settings()
    token = authorization.split(" ", 1)[1]
    try:
        payload = pyjwt.decode(
            token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM]
        )
        user_id = payload.get("sub")
        if user_id is None:
            return None, error_response(401, "UNAUTHORIZED", "authentication required")
        return str(user_id), None
    except Exception:
        return None, error_response(401, "UNAUTHORIZED", "authentication required")
