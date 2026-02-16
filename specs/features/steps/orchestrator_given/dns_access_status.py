"""Bridge Given Step: 已建立的網站的 DNS 存取驗證狀態設定。"""

from behave import given


@given('已建立的網站 "{website_name}" 的 DNS 存取驗證狀態為 "{status}"')
def step_impl(context, website_name, status):


    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 查找網站 subdomain，組合預期的 wordpress_url
    website = context.repos.website.find_by_id(website_id)
    if website:
        url = f"https://{website.subdomain}.mywebsitebuilder.com"
        if status == "failing":
            context.external.http_health_check.set_status_for_url(url, 503)
