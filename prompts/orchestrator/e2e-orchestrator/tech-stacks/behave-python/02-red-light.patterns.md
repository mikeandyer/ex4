# 02 Red Light — Code Patterns (behave-python)

> 對應核心文件：`02-Orchestrator-Red-Light.core.md`

## Orchestrator Service 骨架

```python
# ${SERVICES_DIR}/deployment_pipeline.py

class DeploymentPipeline:
    """部署流程編排器 — 串接所有部署相關 Domain Services。"""

    def __init__(
        self,
        start_deployment,        # StartDeploymentService
        provision_infrastructure, # ProvisionInfrastructureService
        install_wordpress,       # InstallWordPressService
        configure_wordpress,     # ConfigureWordPressService
        configure_dns,           # ConfigureDNSService
        handle_deployment_failure, # HandleDeploymentFailureService
    ):
        self.start_deployment = start_deployment
        self.provision_infrastructure = provision_infrastructure
        # ...

    def execute(self, website_id: str, **kwargs) -> None:
        """執行完整部署流程"""
        raise NotImplementedError  # 紅燈：尚未實作
```

## Bridge Command Steps

```python
# ${STEP_DEFINITIONS_DIR}/orchestrator_commands/deployment_pipeline.py
from behave import when


@when('系統對已建立的網站 "{website_name}" 執行部署流程，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_name, cpu, memory, storage, infra_type):
    """[事件風暴部位: Orchestrator Command - DeploymentPipeline]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    service = context.services.deployment_pipeline
    try:
        result = service.execute(
            website_id=website_id,
            cpu=cpu,
            memory=memory,
            storage=storage,
            infrastructure_type=infra_type,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

## Bridge Given Steps（失敗條件設定）

```python
# Bridge = Name→ID 查找 + 既有 System-Actor Step 的 Fake 呼叫
@given('已建立的網站 "{website_name}" 的基礎設施狀態為 "{status}"')
def step_impl(context, website_name, status):
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")
    # ↓ 查看既有的 aggregate_given/infrastructure_status.py 怎麼呼叫，複製過來
    context.external.infrastructure.set_status(website_id, status)
```

```python
@given('已建立的網站 "{website_name}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_name, status):
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")
    # ↓ 查看既有的 aggregate_given/database_status.py 怎麼呼叫，複製過來
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
```

```python
@given('已建立的網站 "{website_name}" 的子網域已有 DNS 記錄')
def step_impl(context, website_name):
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")
    # ↓ 查看既有的 aggregate_given/dns_record_given.py 怎麼呼叫，複製過來
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.dns.add_existing_record(website.subdomain)
```

## Setup Given Step（管線隔離用）

```python
# ${STEP_DEFINITIONS_DIR}/orchestrator_given/setup_website.py
from behave import given


@given('使用者 "{user_name}" 已建立網站，名稱 "{name}"，產業 "{industry}"')
def step_impl(context, user_name, name, industry):
    """[事件風暴部位: Setup Given - Direct Website Creation]
    直接透過 WebsiteService 建立網站，不透過 API，不觸發自動部署。
    """

    # 取得使用者 ID
    user_id = context.ids.get(user_name)
    if not user_id:
        raise ValueError(f"找不到使用者 '{user_name}' 的 ID")

    # 直接呼叫 WebsiteService（不透過 API，不觸發自動部署）
    service = context.services.website_service
    website = service.create_website(
        user_id=user_id,
        name=name,
        industry=industry,
    )

    # 儲存動態 ID，供後續 Bridge Steps 使用
    context.ids[name] = website.id
```

## Bridge Query Steps

```python
# ${STEP_DEFINITIONS_DIR}/orchestrator_query/query_deployment_logs.py
from behave import when


@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]"""
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)
    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs?type=deployment",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
```

## 更新 environment.py

```python
from ${SERVICES_DIR}.deployment_pipeline import DeploymentPipeline

context.services.deployment_pipeline = DeploymentPipeline(
    start_deployment=context.services.start_deployment,
    provision_infrastructure=context.services.provision_infrastructure,
    install_wordpress=context.services.install_wordpress,
    configure_wordpress=context.services.configure_wordpress,
    configure_dns=context.services.configure_dns,
    handle_deployment_failure=context.services.handle_deployment_failure,
)
```

## 更新 `__init__.py`

```python
# Orchestrator Commands (Bridge)
from .orchestrator_commands import deployment_pipeline

# Orchestrator Given (Setup + Bridge)
from .orchestrator_given import setup_website
from .orchestrator_given import infrastructure_status
from .orchestrator_given import database_status
from .orchestrator_given import dns_record_conflict

# Orchestrator Query (Bridge)
from .orchestrator_query import query_deployment_logs
```

新建的子目錄需要建立 `__init__.py`：
- `${STEP_DEFINITIONS_DIR}/orchestrator_commands/__init__.py`
- `${STEP_DEFINITIONS_DIR}/orchestrator_given/__init__.py`
- `${STEP_DEFINITIONS_DIR}/orchestrator_query/__init__.py`

## 盤點既有步驟範例

| 步驟 | 是否已存在 | 來源 |
|------|-----------|------|
| `user "Alice" authenticates successfully` | 已存在 | User-Actor |
| `user "Alice" creates a website...` | 已存在 | User-Actor（整合測試用） |
| `the operation succeeds` | 已存在 | User-Actor |
| `操作成功` / `操作失敗` | 已存在 | System-Actor |
| `user "Alice" queries website "My Blog"` | 已存在 | User-Actor |
| `回應中應包含：` | 已存在 | System-Actor |
| `日誌應包含：` | 已存在 | System-Actor |
| `使用者 "..." 已建立網站，名稱 "..."，產業 "..."` | **需新增** | Setup Given |
| `系統對已建立的網站 "..." 執行部署流程，...` | **需新增** | Bridge-Command-Handler |
| `查詢已建立的網站 "..." 的部署日誌` | **需新增** | Bridge-Query-Handler |
| `已建立的網站 "..." 的基礎設施狀態為 "..."` | **需新增** | Bridge-Given-Handler |

## 預期紅燈測試結果

```bash
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature

# 預期輸出：
# Failing scenarios:
#   整合測試：狀態不符（PROVISIONING ≠ ACTIVE，因為 API 尚未串接部署）
#   隔離測試：NotImplementedError → AssertionError（DeploymentPipeline 尚未實作）
#
# 0 scenarios passed, 7 failed, 0 error
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
