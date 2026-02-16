"""Setup Given Step: 使用者已建立網站（管線隔離用，不透過 API）。"""

from behave import given

from app.repositories.user_repository import UserRepository
from app.repositories.website_repository import WebsiteRepository
from app.services.website_service import WebsiteService, VALID_INDUSTRIES


# Feature File 使用 enum-style 產業名（如 "TECHNOLOGY"），
# 但 WebsiteService 使用 display-style（如 "Technology"）。
# 建立大寫 → 原始值的對照表。
_INDUSTRY_MAP = {v.upper().replace(" ", "_").replace("&", "AND"): v for v in VALID_INDUSTRIES}


@given('使用者 "{user_name}" 已建立網站，名稱 "{name}"，產業 "{industry}"')
def step_impl(context, user_name, name, industry):
    """[事件風暴部位: Setup Given - Direct Website Creation]
    直接透過 WebsiteService 建立網站，不透過 API，不觸發自動部署。
    """

    # 取得使用者 ID
    user_id = context.ids.get(user_name)
    if not user_id:
        raise ValueError(f"找不到使用者 '{user_name}' 的 ID")

    # 將 enum-style 產業名對應到 display-style
    resolved_industry = _INDUSTRY_MAP.get(industry, industry)

    # 直接呼叫 WebsiteService（不透過 API，不觸發自動部署）
    service = WebsiteService(
        UserRepository(context.db_session),
        WebsiteRepository(context.db_session),
    )
    website = service.create_website(
        user_id=user_id,
        name=name,
        industry=resolved_industry,
    )

    # 儲存動態 ID，供後續 Bridge Steps 使用
    context.ids[name] = website.id

    # 記錄當前使用者名稱，供 Bridge Query Steps 取得 token
    context.memo["current_user_name"] = user_name
