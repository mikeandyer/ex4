"""Bridge Given Step: 已建立的網站的基礎設施狀態設定。"""

from behave import given


@given('已建立的網站 "{website_name}" 的基礎設施狀態為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - Infrastructure State]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 設定 Fake 狀態（與 aggregate_given/infrastructure_status.py 相同邏輯）
    context.external.infrastructure.set_status(website_id, status)
