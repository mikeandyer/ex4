# specs/features/steps/aggregate_given/container_running_status.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的容器運行狀態為 "{status}"')
def step_impl(context, website_id, status):
    """設定 FakeDocker 中容器的運行狀態。"""
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"
    assert website.container_id is not None, f"網站 {website_id} 缺少 container_id"
    assert website.container_port is not None, f"網站 {website_id} 缺少 container_port"

    docker = context.external.docker
    running = status != "stopped"
    docker.register_container(
        website.container_id, website.container_port, running=running,
    )
