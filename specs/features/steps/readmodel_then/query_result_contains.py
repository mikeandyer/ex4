from behave import then


def _camel_to_snake(name):
    """Convert camelCase to snake_case."""
    result = ""
    for i, ch in enumerate(name):
        if ch.isupper() and i > 0:
            result += "_" + ch.lower()
        else:
            result += ch.lower()
    return result


def _check_single_object(data, context):
    """field/description 格式：驗證單一物件的欄位。"""
    for row in context.table:
        field = row["field"]
        snake_field = _camel_to_snake(field)

        assert snake_field in data, \
            f"回應中找不到欄位 '{snake_field}'(原始: '{field}')，回應: {list(data.keys())}"

        actual = data[snake_field]
        expected = row.get("value") or row.get("description")

        if expected in (
            "website identifier",
            "auto-generated subdomain",
            "current deployment step",
            "creation timestamp",
            "deployment start timestamp",
            "completion timestamp",
            "WordPress site URL",
            "WP admin URL",
            "WP admin username",
            "chronologically ordered log entries",
            "total number of log entries",
            "deployment log entries",
            "runtime log entries from pods",
            "up to 50 log entries",
            "total available log count",
        ):
            assert actual is not None, \
                f"欄位 '{snake_field}' 不應為 None"
        elif expected == "between 0 and 100":
            assert 0 <= int(actual) <= 100, \
                f"欄位 '{snake_field}' 應在 0-100 之間，實際為 {actual}"
        elif expected == "100":
            assert int(actual) == 100, \
                f"欄位 '{snake_field}' 應為 100，實際為 {actual}"
        else:
            assert str(actual) == expected, \
                f"欄位 '{snake_field}' 預期為 '{expected}'，實際為 '{actual}'"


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


@then('query result should contain:')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})

    # 根據 DataTable 欄位判斷格式
    if "field" in context.table.headings:
        _check_single_object(data, context)
    else:
        _check_array_items(data, context)
