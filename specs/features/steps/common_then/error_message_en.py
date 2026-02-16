from behave import then


@then('error message should be "{message}"')
def step_impl(context, message):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json()
    # API 錯誤格式: {"success": false, "error": {"code": "...", "message": "..."}}
    actual_message = (
        data.get("error", {}).get("message")
        or data.get("detail")
        or data.get("message")
        or str(data)
    )

    assert message == actual_message, \
        f"預期錯誤訊息為 '{message}'，實際為 '{actual_message}'"
