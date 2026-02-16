from behave import when


@when('user "{user_name}" queries website without id')
def step_impl(context, user_name):
    # 取得 JWT Token
    token = context.memo.get(f"{user_name}_token")
    if not token:
        raise KeyError(f"找不到用戶 '{user_name}' 的 JWT Token")

    # 調用 HTTP GET API，不帶 website ID
    # GET /api/v1/websites/ 會命中 list endpoint，不是 get by id
    # 嘗試用空字串觸發 "websiteId is required" 錯誤
    response = context.api_client.get(
        "/api/v1/websites/ ",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
