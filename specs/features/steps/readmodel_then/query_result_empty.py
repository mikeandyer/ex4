from behave import then


@then('query result should be empty')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json()
    items = data.get("data", [])

    assert isinstance(items, list), f"預期 data 為陣列，實際為 {type(items)}"
    assert len(items) == 0, f"預期查詢結果為空，實際有 {len(items)} 筆資料: {items}"
