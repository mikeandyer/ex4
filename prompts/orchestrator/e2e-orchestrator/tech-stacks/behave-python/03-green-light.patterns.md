# 03 Green Light — Code Patterns (behave-python)

> 對應核心文件：`03-Orchestrator-Green-Light.core.md`

## 測試執行策略

```bash
# Stage 1 開發：先跑隔離測試（快速迭代）
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"

# Stage 2 開發：跑整合測試
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"

# 完成階段：執行全部（總回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

## 紅燈確認指令

```bash
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature
```

---

## Stage 1: Pipeline Implementation

### 方式 A：同步編排（Python try/except）

```python
class DeploymentPipeline:
    def execute(self, website_id: str, cpu: int, memory: str, storage: str, infra_type: str) -> None:
        current_step = None
        try:
            self.start_deployment.execute(website_id)

            current_step = "PROVISION_INFRASTRUCTURE"
            self.provision_infrastructure.execute(website_id, cpu, memory, storage, infra_type)

            current_step = "INSTALL_WORDPRESS"
            self.install_wordpress.execute(website_id)

            current_step = "CONFIGURE_WORDPRESS"
            self.configure_wordpress.execute(website_id)

            current_step = "CONFIGURE_DNS"
            self.configure_dns.execute(website_id)

        except Exception as e:
            if current_step:
                self.handle_deployment_failure.execute(
                    website_id=website_id,
                    failed_step=current_step,
                    error_message=str(e),
                )
```

### 方式 B：Task Queue（Celery）

```python
# 範例概念 — 依 Feature File 描述調整
from celery import shared_task

@shared_task
def deployment_pipeline_task(website_id, cpu, memory, storage, infra_type):
    # 同樣的串接邏輯，但在 worker 中執行
    ...
```

### 方式 C：Workflow Engine（Temporal）

```python
# 範例概念 — 依 Feature File 描述調整
@workflow.defn
class DeploymentWorkflow:
    @workflow.run
    async def run(self, website_id, ...):
        await workflow.execute_activity(start_deployment, ...)
        await workflow.execute_activity(provision_infrastructure, ...)
        ...
```

### Stage 1 完成條件

```bash
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"
# 6 scenarios passed, 0 failed
```

---

## Stage 2: API Wiring

### 修改 FastAPI create_website 端點

```python
# app/api/websites.py — 修改 create_website 端點（概念）
saved = service.create_website(
    user_id=user_id,
    name=body.get("name"),
    description=body.get("description"),
    industry=body.get("industry"),
)

# ↓ 新增：如果有部署參數，自動觸發部署
cpu = body.get("cpu")
if cpu is not None:
    deployment_pipeline = _build_deployment_pipeline(db)
    deployment_pipeline.execute(
        website_id=saved.id,
        cpu=int(cpu),
        memory=body.get("memory"),
        storage=body.get("storage"),
        infrastructure_type=body.get("infrastructureType"),
    )

return JSONResponse(status_code=201, content={...})
```

### Gherkin 整合測試的部署參數

```gherkin
When user "Alice" creates a website with the following details:
  | name               | My Blog    |
  | industry           | TECHNOLOGY |
  | cpu                | 2          |
  | memory             | 4GB        |
  | storage            | 20GB       |
  | infrastructureType | kubernetes |
```

### Stage 2 完成條件

```bash
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"
# 1 scenario passed, 0 failed
```

---

## 完成驗證指令

```bash
# Stage 1
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"

# Stage 2
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"

# 最終驗證（必須）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

**只有當 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore` 顯示所有測試 PASSED 時，才算完成綠燈階段。**

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
