# specs/features/steps/aggregate_given/database_status.py

from behave import given


@given('網站 "{website_id}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_id, status):
    """設定 context.external.wordpress 的 Fake 資料庫狀態。"""
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
