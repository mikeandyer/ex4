# specs/features/steps/aggregate_given/user_creates_website_zh.py

import uuid

from behave import given

from app.models.website import Website
from app.repositories.website_repository import WebsiteRepository


@given('用戶 "{user_name}" 建立網站 "{website_name}"')
def step_impl(context, user_name, website_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    website_id = str(uuid.uuid4())
    subdomain = website_name.lower().replace(" ", "-")

    website = Website(
        id=website_id,
        user_id=user_id,
        name=website_name,
        subdomain=subdomain,
        status="CREATING",
    )

    repository = WebsiteRepository(db_session)
    repository.save(website)

    # 儲存 website ID 到 context
    context.ids[website_name] = website_id
