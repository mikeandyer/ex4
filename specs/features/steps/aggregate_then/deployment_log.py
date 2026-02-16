# specs/features/steps/aggregate_then/deployment_log.py

from behave import then

from app.models.website_log import WebsiteLog


@then('網站 "{website_id}" 的部署日誌應包含：')
def step_impl(context, website_id):
    """[事件風暴部位: Aggregate - WebsiteLog (DEPLOYMENT)]"""
    db_session = context.db_session

    # 查詢該網站的部署日誌
    logs = (
        db_session.query(WebsiteLog)
        .filter_by(website_id=website_id, type="DEPLOYMENT")
        .all()
    )

    for expected_row in context.table:
        expected_step = expected_row["step"]
        expected_status = expected_row["status"]

        matching_log = next(
            (
                log
                for log in logs
                if log.step == expected_step
                and log.status.lower() == expected_status.lower()
            ),
            None,
        )
        assert matching_log is not None, (
            f"找不到符合的部署日誌：step={expected_step}, status={expected_status}。"
            f"實際日誌：{[(l.step, l.status) for l in logs]}"
        )
