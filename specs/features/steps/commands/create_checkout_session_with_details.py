from behave import when


@when('用戶 "{user_name}" 以下列資料建立結帳會話：')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 從 DataTable 讀取欄位（欄位名稱為 key，值為 value）
    row = context.table[0]
    body = {h: row[h] for h in context.table.headings}

    response = context.api_client.post(
        "/api/v1/billing/checkout-sessions",
        headers={"Authorization": f"Bearer {token}"},
        json=body,
    )
    context.last_response = response
