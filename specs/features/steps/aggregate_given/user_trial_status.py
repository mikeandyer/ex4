from behave import given

from app.models.user import User


@given('用戶 "{user_name}" 的試用狀態為：')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    user = db_session.query(User).filter_by(id=user_id).first()
    assert user is not None, f"用戶 '{user_name}' 不存在"

    # 從 DataTable 讀取 trial 狀態（直接欄位名稱格式）
    row = context.table[0]
    if "trial_sites_allowed" in context.table.headings:
        user.trial_sites_allowed = int(row["trial_sites_allowed"])
    if "trial_sites_used" in context.table.headings:
        user.trial_sites_used = int(row["trial_sites_used"])

    db_session.commit()
