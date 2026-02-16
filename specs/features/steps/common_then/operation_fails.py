from behave import then


@then('the operation fails')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"
    assert 400 <= response.status_code < 500, \
        f"預期失敗（4XX），實際 {response.status_code}: {response.text}"
