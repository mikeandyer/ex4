from behave import then


@then('查詢結果應為空')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json()
    inner = data.get("data", [])

    # 支援兩種格式：直接陣列 [] 或包裝物件 {domains: [], total: 0}
    if isinstance(inner, dict):
        # 找到第一個值為 list 的欄位
        items = next((v for v in inner.values() if isinstance(v, list)), [])
    else:
        items = inner

    assert isinstance(items, list), f"預期 data 為陣列，實際為 {type(items)}"
    assert len(items) == 0, f"預期查詢結果為空，實際有 {len(items)} 筆資料: {items}"
