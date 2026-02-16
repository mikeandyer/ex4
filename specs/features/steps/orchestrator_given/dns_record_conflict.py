"""Bridge Given Step: 已建立的網站的子網域已有 DNS 記錄。"""

from behave import given


@given('已建立的網站 "{website_name}" 的子網域已有 DNS 記錄')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Given - DNS Record Conflict]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 查找網站的 subdomain（與 aggregate_given/dns_record_given.py 相同邏輯）
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.dns.add_existing_record(website.subdomain)
