# specs/features/steps/aggregate_given/wordpress_status.py

from behave import given


@given('網站 "{website_id}" 的 WordPress 狀態為 "{status}"')
def step_impl(context, website_id, status):
    """[事件風暴部位: External Service State - WordPress]
    設定 context.external.wordpress 的 Fake 狀態。
    """
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_status(website.subdomain, status)
