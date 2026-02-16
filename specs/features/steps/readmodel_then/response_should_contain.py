# specs/features/steps/readmodel_then/response_should_contain.py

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


@then('回應中應包含：')
def step_impl(context):
    """[事件風暴部位: ReadModel - GetWebsite]"""
    response = context.last_response
    assert response is not None, "沒有 HTTP response"
    assert response.status_code == 200, \
        f"預期 HTTP 200，實際為 {response.status_code}，回應: {response.text}"

    data = response.json().get("data", {})

    for row in context.table:
        field = row["field"]
        expected = row["value"]
        snake_field = _camel_to_snake(field)

        assert snake_field in data, \
            f"回應中找不到欄位 '{snake_field}'(原始: '{field}')，回應: {list(data.keys())}"

        actual = data[snake_field]

        if expected == "(已設定)":
            assert actual is not None, \
                f"欄位 '{snake_field}' 應已設定（不為 None）"
        else:
            assert str(actual) == expected, \
                f"欄位 '{snake_field}' 預期為 '{expected}'，實際為 '{actual}'"
