import uuid

from behave import given

from app.models.website import Website
from app.repositories.website_repository import WebsiteRepository


@given('user "{user_name}" creates website "{website_name}"')
def step_impl(context, user_name, website_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    # 直接寫入 DB 建立前置條件
    website_id = str(uuid.uuid4())
    website = Website(
        id=website_id,
        user_id=user_id,
        name=website_name,
        subdomain=f"{website_name.lower().replace(' ', '-')}-{uuid.uuid4().hex[:6]}",
        status="PROVISIONING",
        current_step="Queued",
        progress_percentage=0,
    )

    repository = WebsiteRepository(db_session)
    repository.save(website)

    # 儲存 website ID 到 context
    context.ids[website_name] = website_id
