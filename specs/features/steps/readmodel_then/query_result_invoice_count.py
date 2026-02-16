from behave import then


@then('查詢結果應包含 {count:d} 筆發票')
def step_impl(context, count):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", [])
    assert isinstance(data, list), f"預期 data 為陣列，實際為 {type(data)}"
    assert len(data) == count, \
        f"預期 {count} 筆發票，實際為 {len(data)} 筆"
