from behave import then

from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


@then('all hosting resources for "{website_name}" should be removed')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 重新整理 session 以取得最新資料
    db_session.expire_all()

    repository = WebsiteRepository(db_session)
    website = repository.find_by_id(website_id)

    # 網站應該不存在或狀態為 DELETED
    assert website is None or website.status == "DELETED", \
        f"網站 '{website_name}' 的託管資源未被移除，狀態為 '{website.status if website else 'N/A'}'"
