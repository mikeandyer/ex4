"""Bridge Given Step: 已建立的網站的資料庫狀態設定。"""

from behave import given


@given('已建立的網站 "{website_name}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - Database State]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 查找網站的 subdomain（與 aggregate_given/database_status.py 相同邏輯）
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
