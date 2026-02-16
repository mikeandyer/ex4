# specs/features/steps/query/get_website_detail.py

from behave import when


@when('查詢網站 "{website_id}" 的詳細資訊')
def step_impl(context, website_id):
    """[事件風暴部位: Query - GetWebsite]"""
    # 使用預設用戶的 JWT Token
    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
