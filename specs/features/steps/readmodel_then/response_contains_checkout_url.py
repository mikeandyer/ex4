from behave import then


@then('回應應包含 checkout_url')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})
    assert "checkout_url" in data, \
        f"回應中找不到 checkout_url 欄位，回應: {response.json()}"
    assert data["checkout_url"], \
        "checkout_url 不應為空"
