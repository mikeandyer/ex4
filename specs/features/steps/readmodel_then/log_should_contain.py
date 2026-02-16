# specs/features/steps/readmodel_then/log_should_contain.py

from behave import then


@then('日誌應包含：')
def step_impl(context):
    """[事件風暴部位: ReadModel - WebsiteLogs]"""
    response = context.last_response
    assert response is not None, "沒有 HTTP response"
    assert response.status_code == 200, \
        f"預期 HTTP 200，實際為 {response.status_code}，回應: {response.text}"

    data = response.json().get("data", {})
    logs = data.get("logs", [])

    for expected_row in context.table:
        expected_step = expected_row["step"]
        expected_status = expected_row["status"]

        matching_log = next(
            (
                log
                for log in logs
                if log.get("step") == expected_step
                and log.get("status", "").lower() == expected_status.lower()
            ),
            None,
        )
        assert matching_log is not None, (
            f"找不到符合的日誌：step={expected_step}, status={expected_status}。"
            f"實際日誌：{[(l.get('step'), l.get('status')) for l in logs]}"
        )

        # 檢查額外欄位（如 message）
        if "message" in expected_row.headings:
            expected_message = expected_row["message"]
            actual_message = matching_log.get("message", "")
            assert expected_message in actual_message, (
                f"日誌 message 不符：預期包含 '{expected_message}'，"
                f"實際為 '{actual_message}'"
            )
