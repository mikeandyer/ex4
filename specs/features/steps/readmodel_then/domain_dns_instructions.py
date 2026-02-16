# specs/features/steps/readmodel_then/domain_dns_instructions.py

from behave import then


@then('查詢結果應包含 DNS 設定指引')
def step_impl(context):

    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})
    assert "setup_instructions" in data, \
        f"回應中找不到 setup_instructions，回應: {data}"

    setup_instructions = data["setup_instructions"]
    assert setup_instructions is not None, \
        f"setup_instructions 不應為 None"
