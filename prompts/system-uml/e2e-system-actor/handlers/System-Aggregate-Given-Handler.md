# Aggregate-Given-Handler (System-Actor E2E Behave Version)

## Trigger
Given 語句描述**Aggregate 的存在狀態**或**外部服務狀態**

**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）：「系統中有以下...」「的...為」「包含」「存在」「有」

**通用判斷**: 如果 Given 是在建立測試的初始資料狀態（而非執行動作），就使用此 Handler

## Task
創建 SQLAlchemy Model → Repository.save() → 儲存 ID 到 context.ids
或配置外部服務 Fake 的狀態 → context.external

## E2E 特色
- 使用 SQLAlchemy ORM Model
- 使用 Repository Pattern（內部用 SQLAlchemy Session）
- 寫入真實的 PostgreSQL 資料庫（Testcontainers）
- 將 Aggregate 的自然鍵（natural key）和 ID 存入 context.ids
- 從 context.db_session 取得資料庫連線
- 使用 context.external 配置外部服務 Fake 的狀態

---

## Steps

### 資料庫狀態設置

1. 從 context 取得 db_session
2. 識別 Aggregate 名稱
3. 從 DBML 提取: 屬性、型別、複合 Key、enum
4. 從 Gherkin 提取: Key 值、屬性值
5. 創建 SQLAlchemy Model instance
6. 使用 Repository.save() 寫入資料庫
7. 將 ID 儲存到 context.ids（格式: `context.ids["{natural_key}"]`）

### 外部服務狀態設置

1. 從 context 取得 external（外部服務 Fake）
2. 識別要配置的外部服務
3. 設定 Fake 的回應行為
4. 不需要寫入資料庫

---

## Pattern Examples (Python Behave)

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

## 外部服務 Fake 設計

### 概念

System-Actor 的 Feature File 中，部分 Given 語句描述的不是資料庫狀態，而是**外部服務的狀態**（基礎設施是否可用、WordPress 是否運行中、DNS 是否衝突等）。

這些狀態需要透過 **Fake 實作**（Port/Adapter 模式）來配置。

### 原則

1. Domain Service 依賴 Port Interface（抽象介面）
2. 測試環境注入 Fake Implementation
3. Given 步驟配置 Fake 的行為
4. When 步驟呼叫 Domain Service，Service 透過 Port 取得外部服務狀態

### 範例：基礎設施 Port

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

## Critical Rules

### R1: 必須查詢 DBML
在實作 Aggregate 的時候不能憑空猜測屬性名稱和型別。必須從 DBML 讀取完整的 Aggregate 定義。

### R2: 使用 SQLAlchemy ORM
必須使用 SQLAlchemy Model，不能使用字典或普通類別。

```python
# ✅ 正確：使用 SQLAlchemy Model
website = Website(id="WEB-001", name="My Blog", status="DEPLOYING")

# ❌ 錯誤：使用字典
website = {"id": "WEB-001", "name": "My Blog", "status": "DEPLOYING"}
```

### R3: 使用 Repository Pattern
必須透過 Repository 來操作資料庫，Repository 內部使用 SQLAlchemy Session。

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
每個 Given 中創建的 Aggregate 都要將其 natural key 儲存到 context.ids。

```python
# ✅ 正確：儲存到 context.ids
context.ids["WEB-001"] = website.id

# ❌ 錯誤：沒有儲存
repository.save(website)
```

### R6: 從 context.db_session 取得 Session
必須從 context 取得 db_session，不自己創建。

### R7: 使用 merge 而非 add
Repository.save() 應使用 `session.merge()` 而非 `session.add()`，以支援 upsert 語意。

### R8: 外部服務狀態使用 context.external
不寫入資料庫，改為配置 Fake 的行為。

```python
# ✅ 正確：配置 Fake
context.external.infrastructure.set_status(website_id, "unavailable")

# ❌ 錯誤：寫入資料庫模擬外部狀態
db_session.execute("INSERT INTO infra_status ...")
```

---

## File Organization

### 建議的檔案結構

```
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
