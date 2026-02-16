# specs/features/steps/aggregate_given/deployment_completed_event_zh.py

from behave import given

from app.repositories.website_repository import WebsiteRepository


@given('事件：網站 "{website_name}" 部署完成')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    repository = WebsiteRepository(db_session)
    website = repository.find_by_id(website_id)

    if website is None:
        raise ValueError(f"找不到網站 '{website_name}' (ID: {website_id})")

    website.status = "ACTIVE"
    repository.save(website)
