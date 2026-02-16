from behave import then


@then('each log entry should contain:')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})
    logs = data.get("logs", [])
    assert len(logs) > 0, "log entries 為空"

    expected_fields = [row["field"] for row in context.table]

    for i, log_entry in enumerate(logs):
        for field in expected_fields:
            assert field in log_entry, \
                f"log entry [{i}] 中缺少欄位 '{field}'，實際欄位: {list(log_entry.keys())}"
