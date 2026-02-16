from behave import when


@when('未認證用戶建立帳務管理入口會話')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.post(
        "/api/v1/billing/portal-sessions",
        json={},
    )
    context.last_response = response
