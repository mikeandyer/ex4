from behave import then


def _check_single_object(data, context):
    """field/value 格式：驗證單一物件的欄位。"""
    for row in context.table:
        field = row["field"]
        expected = row.get("value") or row.get("description")

        assert field in data, \
            f"回應中找不到欄位 '{field}'，回應: {list(data.keys())}"

        actual = data[field]

        if expected is None or expected == "":
            assert actual is not None, f"欄位 '{field}' 不應為 None"
        else:
            assert str(actual) == expected, \
                f"欄位 '{field}' 預期為 '{expected}'，實際為 '{actual}'"


def _check_array_items(result, context):
    """陣列格式：驗證 DataTable 每一列都能在回應陣列中找到對應項目。"""
    if isinstance(result, list):
        items = result
    elif isinstance(result, dict):
        list_values = [v for v in result.values() if isinstance(v, list)]
        items = list_values[0] if list_values else [result]
    else:
        items = []

    for row in context.table:
        expected = {h: row[h] for h in context.table.headings}
        found = any(
            all(str(item.get(k, "")) == v for k, v in expected.items())
            for item in items
        )
        assert found, f"找不到符合 {expected} 的項目，實際資料: {items}"


@then('查詢結果應包含：')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})

    # 根據 DataTable 欄位判斷格式
    if "field" in context.table.headings:
        _check_single_object(data, context)
    else:
        _check_array_items(data, context)
