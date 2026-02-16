from behave import given

from app.repositories.website_repository import WebsiteRepository


@given('website "{website_name}" is suspended')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 更新 website status 為 SUSPENDED
    website_repo = WebsiteRepository(db_session)
    website = website_repo.find_by_id(website_id)
    website.status = "SUSPENDED"
    website_repo.save(website)
