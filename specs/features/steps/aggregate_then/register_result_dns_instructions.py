# specs/features/steps/aggregate_then/register_result_dns_instructions.py

from behave import then


@then('註冊結果應包含 DNS 設定指引：')
def step_impl(context):

    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})
    setup_instructions = data.get("setup_instructions")

    assert setup_instructions is not None, \
        f"回應中找不到 setup_instructions，回應: {data}"

    for row in context.table:
        expected = {h: row[h] for h in context.table.headings}
        found = False

        if isinstance(setup_instructions, list):
            found = any(
                all(str(item.get(k, "")) == v for k, v in expected.items())
                for item in setup_instructions
            )
        elif isinstance(setup_instructions, dict):
            found = all(
                str(setup_instructions.get(k, "")) == v
                for k, v in expected.items()
            )

        assert found, \
            f"setup_instructions 中找不到符合 {expected} 的項目，" \
            f"實際資料: {setup_instructions}"
