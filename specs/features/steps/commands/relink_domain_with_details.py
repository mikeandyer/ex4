from behave import when


@when('用戶 "{user_name}" 以下列資料移轉網域：')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 從 DataTable 讀取欄位
    row = context.table[0]
    domain_id = row["domain_id"]
    new_website_id = row["new_website_id"]

    response = context.api_client.post(
        f"/api/v1/domains/{domain_id}/relink",
        headers={"Authorization": f"Bearer {token}"},
        json={"new_website_id": new_website_id},
    )
    context.last_response = response
