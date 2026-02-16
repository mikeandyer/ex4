"""Bridge Query Step: 查詢已建立的網站的部署日誌。"""

from behave import when


@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 取得 JWT Token（從 Background 的 authenticate 步驟）
    current_user = context.memo.get("current_user_name")
    token = context.memo.get(f"{current_user}_token") if current_user else None
    if not token:
        raise ValueError("找不到已認證使用者的 JWT Token")

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs?type=deployment",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
