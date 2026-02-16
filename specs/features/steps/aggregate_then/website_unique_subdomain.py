from behave import then

from app.repositories.website_repository import WebsiteRepository


@then('website "{website_name}" should have a unique subdomain')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    repository = WebsiteRepository(db_session)
    website = repository.find_by_id(website_id)

    assert website is not None, f"網站 '{website_name}' 不存在"
    assert website.subdomain is not None and website.subdomain != "", \
        f"網站 '{website_name}' 的 subdomain 為空"

    # 驗證唯一性：該 subdomain 只有一筆記錄
    count = repository.count_by_subdomain(website.subdomain)
    assert count == 1, \
        f"subdomain '{website.subdomain}' 不唯一，出現 {count} 次"
