# specs/features/steps/query/get_website_deployment_logs.py

from behave import when


@when('查詢網站 "{website_id}" 的部署日誌')
def step_impl(context, website_id):
    """[事件風暴部位: Query - GetWebsiteLogs (DEPLOYMENT)]"""
    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs?type=deployment",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
