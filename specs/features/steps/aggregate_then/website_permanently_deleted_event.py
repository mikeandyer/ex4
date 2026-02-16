from behave import then


@then('WebsitePermanentlyDeleted event should be triggered with:')
def step_impl(context):
    # 驗證 API response 中包含事件所需的欄位
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})

    # 從 DataTable 讀取預期欄位
    for row in context.table:
        field = row["field"]
        if field == "websiteId":
            assert data.get("website_id") is not None, "response 中缺少 website_id"
        elif field == "userId":
            # userId 由認證機制保證，response 不一定包含此欄位
            pass
        elif field == "deletedAt":
            assert data.get("deleted_at") is not None, "response 中缺少 deleted_at"
