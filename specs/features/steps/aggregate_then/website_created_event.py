from behave import then

from app.repositories.website_repository import WebsiteRepository


@then('WebsiteCreated event should be triggered with:')
def step_impl(context):
    # 驗證 API response 中包含事件所需的欄位
    response = context.last_response
    assert response is not None, "沒有 HTTP response"

    data = response.json().get("data", {})

    # 從 DataTable 讀取預期欄位
    for row in context.table:
        field = row["field"]
        if field == "websiteId":
            assert data.get("id") is not None, "response 中缺少 websiteId"
        elif field == "userId":
            # response 不含 user_id，從 DB 驗證
            website_id = data.get("id")
            assert website_id is not None, "無法驗證 userId：response 中缺少 websiteId"
            repository = WebsiteRepository(context.db_session)
            website = repository.find_by_id(website_id)
            assert website is not None, f"網站 {website_id} 不存在"
            assert website.user_id is not None, "website 的 user_id 為空"
        elif field == "createdAt":
            assert data.get("created_at") is not None, "response 中缺少 createdAt"
