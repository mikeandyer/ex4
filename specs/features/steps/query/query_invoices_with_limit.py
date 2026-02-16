from behave import when


@when('用戶 "{user_name}" 查詢發票記錄，limit 為 {limit:d}')
def step_impl(context, user_name, limit):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.get(
        f"/api/v1/billing/invoices?limit={limit}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response

    # 若成功，存入 query_result
    if response.status_code == 200:
        context.query_result = response.json().get("data")
