from behave import then

from app.repositories.website_repository import WebsiteRepository


@then('website "{website_name}" should exist for user "{user_name}"')
def step_impl(context, website_name, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]

    repository = WebsiteRepository(db_session)
    website = repository.find_by_name_and_user(website_name, user_id)

    assert website is not None, \
        f"網站 '{website_name}' 不存在於用戶 '{user_name}' 名下"

    # 儲存 website ID 到 context（供後續 Then 使用）
    context.ids[website_name] = website.id
