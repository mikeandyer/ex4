# specs/features/steps/aggregate_given/user_paid_websites_count.py

import uuid

from behave import given

from app.models.website import Website
from app.repositories.website_repository import WebsiteRepository


@given('用戶 "{user_name}" 擁有 {count:d} 個付費網站')
def step_impl(context, user_name, count):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    repository = WebsiteRepository(db_session)

    for i in range(count):
        website_id = str(uuid.uuid4())
        website = Website(
            id=website_id,
            user_id=user_id,
            name=f"paid-site-{i + 1}",
            subdomain=f"paid-site-{i + 1}-{uuid.uuid4().hex[:8]}",
            status="ACTIVE",
            subscription_status="ACTIVE",
        )
        repository.save(website)
