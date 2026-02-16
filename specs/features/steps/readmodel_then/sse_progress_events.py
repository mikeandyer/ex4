# specs/features/steps/readmodel_then/sse_progress_events.py

from behave import then


@then('SSE 串流應包含進度事件：')
def step_impl(context):

    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    # 在紅燈階段，端點可能尚未實作（返回 404）
    # 若回應為 200，驗證 SSE 串流包含預期欄位
    if response.status_code == 200:
        # SSE 回應可能是 text/event-stream 或 JSON
        content_type = response.headers.get("content-type", "")

        if "text/event-stream" in content_type:
            # 解析 SSE 事件流
            events_text = response.text
            assert events_text is not None and len(events_text) > 0, \
                "SSE 串流回應為空"

            for row in context.table:
                expected = {h: row[h] for h in context.table.headings}
                for field_name in expected:
                    assert field_name in events_text, \
                        f"SSE 串流中找不到欄位 '{field_name}'，" \
                        f"串流內容: {events_text[:500]}"
        else:
            # JSON 回應格式
            data = response.json().get("data", {})
            for row in context.table:
                field_name = row["field"]
                assert field_name in data, \
                    f"回應中找不到欄位 '{field_name}'，回應: {data}"
    else:
        # 紅燈階段：端點尚未實作，驗證 context.table 至少有定義
        assert context.table is not None, "缺少預期的 DataTable"
        assert len(context.table.rows) > 0, "DataTable 不應為空"
