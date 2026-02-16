from behave import then

from app.repositories.website_repository import WebsiteRepository


@then('website "{website_name}" industry should be "{industry}"')
def step_impl(context, website_name, industry):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    repository = WebsiteRepository(db_session)
    website = repository.find_by_id(website_id)

    assert website is not None, f"網站 '{website_name}' 不存在"
    assert website.industry == industry, \
        f"預期產業為 '{industry}'，實際為 '{website.industry}'"
