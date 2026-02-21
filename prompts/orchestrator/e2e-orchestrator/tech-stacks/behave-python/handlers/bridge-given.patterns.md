# Bridge-Given-Handler — Code Patterns (behave-python)

> 對應核心文件：`handlers/Bridge-Given-Handler.core.md`

## Pattern A: Bridge Given 通用模板

```python
from behave import given


@given('已建立的網站 "{website_name}" 的{某狀態}為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - {State Description}]"""

    # 第一步：Bridge — Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 第二步（可選）：如果 Fake 方法需要 subdomain 等衍生屬性，從 DB 查詢
    # website = context.repos.website.find_by_id(website_id)
    # subdomain = website.subdomain

    # 第三步：呼叫 Fake 方法（與既有 System-Actor Step 相同）
    # → 查看 ${STEP_DEFINITIONS_DIR}/aggregate_given/ 中同功能的 Step，
    #   複製它的 context.external.xxx 呼叫
    ...
```

## Pattern A 範例：如何從既有 Step 推導

假設既有的 System-Actor Step 是：

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/database_status.py（既有）
@given('網站 "{website_id}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_id, status):
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
```

那麼 Bridge 版本就是：

```python
# ${STEP_DEFINITIONS_DIR}/orchestrator_given/database_status.py（新增）
@given('已建立的網站 "{website_name}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - Database State]"""

    # Bridge: Name → ID
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 以下邏輯與既有 System-Actor Step 相同
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
```

---

## Pattern B: Prerequisite Given 範例

```python
from behave import given


@given('已建立的網站 "{website_name}" 已完成部署前置步驟至 {target_step}')
def step_impl(context, website_name, target_step):
    """[事件風暴部位: Prerequisite Given - Advance Deployment State]"""

    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 步驟推進映射（按部署流程順序）
    step_sequence = [
        "START_DEPLOYMENT",
        "PROVISION_INFRASTRUCTURE",
        "INSTALL_WORDPRESS",
        "CONFIGURE_WORDPRESS",
        "CONFIGURE_DNS",
    ]

    if target_step not in step_sequence:
        raise ValueError(f"未知的部署步驟：{target_step}")
    target_index = step_sequence.index(target_step)

    # 依序呼叫 Services 直到目標步驟（含）
    step_services = {
        "START_DEPLOYMENT": context.services.start_deployment,
        "PROVISION_INFRASTRUCTURE": context.services.provision_infrastructure,
        "INSTALL_WORDPRESS": context.services.install_wordpress,
        "CONFIGURE_WORDPRESS": context.services.configure_wordpress,
        "CONFIGURE_DNS": context.services.configure_dns,
    }

    for i in range(target_index + 1):
        step_name = step_sequence[i]
        service = step_services[step_name]
        service.execute(website_id=website_id)
```

---

## Pattern C: Global State Given 範例

```python
from behave import given


@given('共享 MySQL 狀態為 "{status}"')
def step_impl(context, status):
    """[事件風暴部位: Global State Given - MySQL Availability]"""
    context.external.mysql.set_available(status != "unavailable")
```

```python
@given('Docker Engine 狀態為 "{status}"')
def step_impl(context, status):
    context.external.docker.set_available(status != "unavailable")
```

```python
@given('Cloudflare API 狀態為 "{status}"')
def step_impl(context, status):
    context.external.dns.set_api_status(status)
```

---

## Critical Rules 程式碼範例

### R1: 必須從 context.ids 查找 ID（Pattern A、B）

```python
# 正確
website_id = context.ids.get(website_name)

# 錯誤
website_id = "WEB-001"
```

### R2: 找不到 ID 時 raise ValueError

```python
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")
```

### R3: 參考既有 Fake 實作（Pattern A、C）

```python
# 正確：查看既有 Step 怎麼呼叫，然後複製
context.external.wordpress.set_db_status(website.subdomain, status)

# 錯誤：猜測 Fake API
context.external.database.set_status(website_id, status)  # 可能不存在
```

### R4: 需要 DB 查詢時使用 Repository（Pattern A）

```python
# 正確：使用 Repository
website = context.repos.website.find_by_id(website_id)

# 錯誤：直接用 Session
website = context.db_session.query(Website).filter_by(id=website_id).first()
```

### R5: Prerequisite Given 使用 context.services（Pattern B）

```python
# Pattern B：合理（推進部署狀態）
context.services.start_deployment.execute(website_id=website_id)

# Pattern A、C：不應在 Given 中呼叫 Service
# context.services.provision_infrastructure.execute(website_id)  # 錯誤
```

### R6: Prerequisite Given 不儲存結果（Pattern B）

```python
# 正確：直接呼叫，不存結果
service.execute(website_id=website_id)

# 錯誤：像 Bridge-Command 一樣存結果
# context.last_result = service.execute(...)  # 錯誤
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator_given/
    ├── __init__.py
    ├── setup_website.py                 # Setup Given（在 01-Step-Templates 定義）
    ├── prerequisite_deployment_step.py  # Pattern B: 推進部署階段
    ├── infrastructure_status.py         # Pattern A: 基礎設施狀態設定
    ├── database_status.py               # Pattern A: 資料庫連線狀態設定
    ├── dns_record_conflict.py           # Pattern A: DNS 記錄衝突設定
    ├── mysql_global_status.py           # Pattern C: MySQL 全域狀態
    ├── docker_global_status.py          # Pattern C: Docker 全域狀態
    ├── cloudflare_api_status.py         # Pattern C: Cloudflare API 狀態
    └── nginx_global_status.py           # Pattern C: Nginx 全域狀態
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
