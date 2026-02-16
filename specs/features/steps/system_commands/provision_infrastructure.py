# specs/features/steps/system_commands/provision_infrastructure.py

from behave import when, use_step_matcher

use_step_matcher('re')


@when('系統對網站 "(?P<website_id>[^"]*)" 配置基礎設施，CPU (?P<cpu>\\d+) 核、記憶體 "(?P<memory>[^"]*)"、儲存 "(?P<storage>[^"]*)"，類型 "(?P<infra_type>[^"]*)"')
def step_impl(context, website_id, cpu, memory, storage, infra_type):
    """[事件風暴部位: System Command - ProvisionInfrastructure]"""
    service = context.services.provision_infrastructure
    cpu = int(cpu)

    try:
        result = service.execute(
            website_id=website_id,
            cpu=cpu,
            memory=memory,
            storage=storage,
            infra_type=infra_type,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None


use_step_matcher('parse')
