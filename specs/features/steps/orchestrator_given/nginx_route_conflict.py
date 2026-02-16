"""Bridge Given Step: 已建立的網站的子網域已有 Nginx 路由設定。"""

from behave import given


@given('已建立的網站 "{website_name}" 的子網域已有 Nginx 路由設定')
def step_impl(context, website_name):


    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 查找網站 subdomain，設定 FakeNginx 已有路由
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.nginx.add_existing_route(website.subdomain)
