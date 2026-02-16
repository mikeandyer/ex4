from behave import when


@when('用戶查詢定價方案')
def step_impl(context):
    # 公開端點，不需要認證
    response = context.api_client.get(
        "/api/v1/billing/prices",
    )
    context.last_response = response

    # 若成功，存入 query_result
    if response.status_code == 200:
        context.query_result = response.json().get("data")
