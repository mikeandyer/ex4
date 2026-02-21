# 04 Refactoring — Code Patterns (behave-python)

> 對應核心文件：`04-Orchestrator-Refactoring.core.md`

## 測試指令

```bash
# 重構前後都執行，確認綠燈
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

## 常見 Python 重構範例

### 提取 Bridge ID 查找 helper

```python
# ${HELPERS_DIR}/bridge_helper.py（重構後）

def resolve_id(context, resource_name: str) -> str:
    """從 context.ids 查找動態 ID，找不到時 raise ValueError。"""
    resource_id = context.ids.get(resource_name)
    if not resource_id:
        raise ValueError(f"找不到資源 '{resource_name}' 的 ID，請確認 Background 步驟正確執行")
    return resource_id
```

```python
# 重構前
@when('系統對已建立的網站 "{website_name}" 執行部署流程...')
def step_impl(context, website_name, ...):
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")
    ...

# 重構後
from ${HELPERS_DIR}.bridge_helper import resolve_id

@when('系統對已建立的網站 "{website_name}" 執行部署流程...')
def step_impl(context, website_name, ...):
    website_id = resolve_id(context, website_name)
    ...
```

### 改善 Pipeline 的 step 追蹤

```python
# 重構前
class DeploymentPipeline:
    def execute(self, website_id, ...):
        current_step = None
        try:
            self.start_deployment.execute(website_id)
            current_step = "PROVISION_INFRASTRUCTURE"
            self.provision_infrastructure.execute(...)
            ...

# 重構後（使用步驟列表）
class DeploymentPipeline:
    STEPS = [
        ("START_DEPLOYMENT", "start_deployment"),
        ("PROVISION_INFRASTRUCTURE", "provision_infrastructure"),
        ...
    ]

    def execute(self, website_id, ...):
        current_step = None
        try:
            for step_name, service_attr in self.STEPS:
                current_step = step_name
                service = getattr(self, service_attr)
                service.execute(website_id=website_id, ...)
        except Exception as e:
            ...
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
