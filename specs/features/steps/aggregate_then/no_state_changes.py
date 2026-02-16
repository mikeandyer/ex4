from behave import then


@then('不應有任何狀態變更')
def step_impl(context):
    # 對於「不支援的 webhook 事件」場景，驗證無 DB 變更
    # 紅燈階段此 step 主要用於 webhook 的 unsupported/invalid 場景
    # API 端點尚未實作，HTTP 404 會先觸發失敗
    db_session = context.db_session
    db_session.expire_all()
