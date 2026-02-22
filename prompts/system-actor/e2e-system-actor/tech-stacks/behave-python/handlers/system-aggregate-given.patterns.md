# Aggregate-Given-Handler Patterns (Python + Behave)

> 本檔案包含 System-Aggregate-Given-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-Aggregate-Given-Handler.core.md`

---

## Import Patterns

```python
from behave import given
from app.models.website import Website
from app.models.deployment import Deployment
from app.models.deployment_log import DeploymentLog
from app.repositories.website_repository import WebsiteRepository
from app.repositories.deployment_repository import DeploymentRepository
from app.repositories.deployment_log_repository import DeploymentLogRepository
```

---

## Pattern Examples

### Pattern 1: 建立網站（DataTable）

```gherkin
Given 系統中有以下網站：
  | websiteId | siteName | industryTheme | status    | subdomain   |
  | WEB-001   | My Blog  | TECHNOLOGY    | DEPLOYING | my-blog-123 |
```

```python
from behave import given
from app.models.website import Website
from app.repositories.website_repository import WebsiteRepository


@given('系統中有以下網站：')
def step_impl(context):
    db_session = context.db_session
    repository = WebsiteRepository(db_session)

    for row in context.table:
        website = Website(
            id=row['websiteId'],
            name=row['siteName'],
            industry=row.get('industryTheme'),
            status=row['status'],
            subdomain=row.get('subdomain'),
        )
        repository.save(website)

        # 儲存 ID 到 context
        context.ids[row['websiteId']] = website.id
```

### Pattern 2: 建立部署日誌（關聯 DataTable）

```gherkin
Given 網站 "WEB-001" 的部署日誌為：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
  | INSTALL_WORDPRESS        | completed |
```

```python
from behave import given
from app.models.deployment import Deployment
from app.models.deployment_log import DeploymentLog
from app.repositories.deployment_repository import DeploymentRepository
from app.repositories.deployment_log_repository import DeploymentLogRepository


@given('網站 "{website_id}" 的部署日誌為：')
def step_impl(context, website_id):
    db_session = context.db_session
    deployment_repo = DeploymentRepository(db_session)
    log_repo = DeploymentLogRepository(db_session)

    # 建立或取得 Deployment
    deployment = deployment_repo.find_by_website_id(website_id)
    if deployment is None:
        deployment = Deployment(
            id=f"DEP-{website_id}",
            website_id=website_id,
        )
        deployment_repo.save(deployment)
        context.ids[f"deployment_{website_id}"] = deployment.id

    # 建立部署日誌
    status_mapping = {
        "completed": "COMPLETED",
        "running": "RUNNING",
        "failed": "FAILED",
    }

    for row in context.table:
        log = DeploymentLog(
            deployment_id=deployment.id,
            step_name=row['stepName'],
            status=status_mapping.get(row['status'], row['status']),
        )
        log_repo.save(log)
```

### Pattern 3: 外部服務狀態（基礎設施）

```gherkin
Given 網站 "WEB-001" 的基礎設施狀態為 "unavailable"
```

```python
from behave import given


@given('網站 "{website_id}" 的基礎設施狀態為 "{state}"')
def step_impl(context, website_id, state):
    # 配置外部服務 Fake 的回應行為
    context.external.infrastructure.set_status(website_id, state)
```

### Pattern 4: 外部服務狀態（WordPress）

```gherkin
Given 網站 "WEB-001" 的 WordPress 狀態為 "stopped"
```

```python
from behave import given


@given('網站 "{website_id}" 的 WordPress 狀態為 "{state}"')
def step_impl(context, website_id, state):
    context.external.wordpress.set_status(website_id, state)
```

### Pattern 5: 外部服務狀態（資料庫連線）

```gherkin
Given 網站 "WEB-001" 的資料庫狀態為 "unreachable"
```

```python
from behave import given


@given('網站 "{website_id}" 的資料庫狀態為 "{state}"')
def step_impl(context, website_id, state):
    context.external.database.set_status(website_id, state)
```

### Pattern 6: DNS 記錄衝突

```gherkin
Given 系統中已有以下 DNS 記錄：
  | subdomain   |
  | my-blog-123 |
```

```python
from behave import given


@given('系統中已有以下 DNS 記錄：')
def step_impl(context):
    for row in context.table:
        context.external.dns.add_existing_record(row['subdomain'])
```

---

## 外部服務 Fake 設計範例

### Port Interface + Fake Implementation

```python
# app/ports/infrastructure_port.py（Port Interface）
from abc import ABC, abstractmethod

class InfrastructurePort(ABC):
    @abstractmethod
    def check_status(self, website_id: str) -> str:
        """回傳基礎設施狀態: 'available' | 'unavailable'"""
        pass

# ${HELPERS_DIR}/fake_infrastructure.py（Fake Implementation）
class FakeInfrastructure(InfrastructurePort):
    def __init__(self):
        self._statuses = {}  # website_id → status

    def set_status(self, website_id: str, status: str):
        """Given 步驟使用此方法配置狀態"""
        self._statuses[website_id] = status

    def check_status(self, website_id: str) -> str:
        return self._statuses.get(website_id, "available")
```

---

## Context 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `context.db_session` | 取得 SQLAlchemy Session | `db_session = context.db_session` |
| `context.table` | 讀取 Gherkin DataTable | `for row in context.table:` |
| `context.external` | 取得外部服務 Fake 容器 | `context.external.infrastructure.set_status(...)` |
| `context.ids` | 儲存 Aggregate ID | `context.ids["WEB-001"] = website.id` |

---

## Critical Rules（程式碼範例）

### R2: 使用 SQLAlchemy ORM

```python
# ✅ 正確：使用 SQLAlchemy Model
website = Website(id="WEB-001", name="My Blog", status="DEPLOYING")

# ❌ 錯誤：使用字典
website = {"id": "WEB-001", "name": "My Blog", "status": "DEPLOYING"}
```

### R3: 使用 Repository Pattern

```python
# ✅ 正確：使用 Repository
repository = WebsiteRepository(context.db_session)
repository.save(website)

# ❌ 錯誤：直接使用 Session
context.db_session.add(website)
context.db_session.commit()
```

### R4: 中文狀態映射到英文 enum

```python
# ✅ status="DEPLOYING"
# ❌ status="部署中"
```

### R5: 儲存 ID 到 context.ids

```python
# ✅ 正確：儲存到 context.ids
context.ids["WEB-001"] = website.id

# ❌ 錯誤：沒有儲存
repository.save(website)
```

### R7: 使用 merge 而非 add

Repository.save() 應使用 `session.merge()` 而非 `session.add()`，以支援 upsert 語意。

### R8: 外部服務狀態使用 context.external

```python
# ✅ 正確：配置 Fake
context.external.infrastructure.set_status(website_id, "unavailable")

# ❌ 錯誤：寫入資料庫模擬外部狀態
db_session.execute("INSERT INTO infra_status ...")
```

---

## File Organization

```
# 放置位置見 ${ARCHITECTURE_PATH}
app/
├── models/                  # SQLAlchemy Models
│   ├── website.py
│   ├── deployment.py
│   └── deployment_log.py
├── repositories/            # Repository 實作
│   ├── website_repository.py
│   ├── deployment_repository.py
│   └── deployment_log_repository.py
└── ports/                   # Port Interfaces
    ├── infrastructure_port.py
    ├── wordpress_port.py
    └── dns_port.py

${FEATURE_DIR}/
├── environment.py                 # Behave hooks（初始化 context）
├── helpers/                       # Fake Implementations（${HELPERS_DIR}）
│   ├── fake_infrastructure.py
│   ├── fake_wordpress.py
│   └── fake_dns.py
└── steps/                         # ${STEP_DEFINITIONS_DIR}
    └── aggregate_given/           # Aggregate Given Step Definitions
        ├── website_fixture.py
        ├── deployment_log_fixture.py
        ├── infrastructure_state.py
        ├── wordpress_state.py
        ├── database_state.py
        └── dns_records.py
```

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
