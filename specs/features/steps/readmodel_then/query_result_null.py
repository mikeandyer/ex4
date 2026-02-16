from behave import then


@then('查詢結果應為 null')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data")
    assert data is None, \
        f"預期查詢結果為 null，實際為 {data}"
