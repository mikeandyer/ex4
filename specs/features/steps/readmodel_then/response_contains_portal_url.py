from behave import then


@then('回應應包含 portal_url')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})
    assert "portal_url" in data, \
        f"回應中找不到 portal_url 欄位，回應: {response.json()}"
    assert data["portal_url"], \
        "portal_url 不應為空"
