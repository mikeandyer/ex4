from behave import when


@when('user "{user_name}" creates a website with the following details:')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 從 DataTable 讀取欄位（key-value 格式）
    # behave 將第一列視為 headings，需額外處理
    body = {}
    body[context.table.headings[0]] = context.table.headings[1]
    for row in context.table:
        key = row[0]
        value = row[1]
        body[key] = value

    response = context.api_client.post(
        "/api/v1/websites",
        headers={"Authorization": f"Bearer {token}"},
        json=body,
    )
    context.last_response = response

    # 若成功，儲存 website ID 到 context
    if response.status_code in [200, 201]:
        data = response.json().get("data", {})
        if data.get("id"):
            website_name = body.get("name", "")
            context.ids[website_name] = data["id"]
