# Bridge-Given-Handler (Orchestrator E2E Behave Version)

## Trigger
Given 語句描述 Orchestrator 測試中的**前置狀態設定**

**本 Handler 涵蓋三類 Pattern**：

| Pattern | 識別規則 | 範例 |
|---------|---------|------|
| **A: Bridge Given（資源級 Fake 狀態）** | 「已建立的」+ 資源名稱 + 狀態設定 | `已建立的網站 "..." 的子網域已有 DNS 記錄` |
| **B: Prerequisite Given（推進部署階段）** | 「已建立的」+ 資源名稱 + 「已完成」+ 步驟 | `已建立的網站 "..." 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE` |
| **C: Global State Given（全域 Fake 狀態）** | 不含「已建立的」，描述全域服務狀態 | `共享 MySQL 狀態為 "unavailable"` |

## 與 System-Actor Aggregate-Given-Handler 的差異

| 面向 | System-Actor Aggregate-Given | Pattern A (Bridge Given) | Pattern B (Prerequisite) | Pattern C (Global State) |
|------|------------------------------|-------------------------|--------------------------|--------------------------|
| ID 來源 | Gherkin 帶 ID（`"WEB-001"`） | `context.ids[name]` | `context.ids[name]` | **無（不需要 ID）** |
| 呼叫對象 | Repository / context.external | context.external（Fake） | **context.services（多個）** | context.external（Fake） |
| 範圍 | 特定資源 | 特定資源 | 特定資源 | **全域** |
| 用途 | DB 資料建立 / Fake 狀態 | 失敗場景條件 | **推進部署階段** | **全域基礎設施故障** |

---

## Pattern A: Bridge Given（資源級 Fake 狀態設定）

### 識別規則
- 語句中包含「已建立的」+ 資源名稱
- 描述外部服務或系統狀態的設定
- 出現在 When 之前（失敗場景的前置條件）

### 實作流程

1. **從 context.ids 查找動態 ID**
2. **若找不到 ID，raise ValueError**
3. **查看既有的 System-Actor Given Step**，了解它呼叫哪個 Fake 方法
4. **（可選）從 DB 查詢相關屬性**（如 subdomain）
5. **呼叫同一個 Fake 方法**

### 核心原則：參考既有 System-Actor Given Step

Bridge-Given 的實作**不應猜測 Fake API**。正確做法是：

1. 找到功能相同的既有 System-Actor Given Step（用 ID 的版本）
2. 看它呼叫了哪個 `context.external.xxx` 的什麼方法
3. 在 Bridge 版本中呼叫同一個方法，只是把 ID 來源改為 `context.ids[name]` 查找

```
既有 System-Actor Step                    Bridge Step（你要寫的）
─────────────────────                    ──────────────────────
@given('網站 "{website_id}" 的X為 "Y"')  @given('已建立的網站 "{name}" 的X為 "Y"')
def step_impl(context, website_id):      def step_impl(context, name):
                                             website_id = context.ids.get(name)
    context.external.xxx.method(...)         context.external.xxx.method(...)
                                             ↑ 同一個 Fake 方法呼叫
```

### 通用模板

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

### 範例：如何從既有 Step 推導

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

### 何時需要 DB 查詢？

- 既有 Step 直接用 `website_id` 呼叫 Fake → Bridge 版本不需要額外 DB 查詢
- 既有 Step 先查 DB 取 `subdomain` 再呼叫 Fake → Bridge 版本也需要查 DB

---

## Pattern B: Prerequisite Given（推進部署階段）

### 識別規則
- 語句中包含「已建立的」+ 資源名稱 + 「已完成」+ 步驟名稱
- 出現在 Background 中，Setup Given 之後
- 目的：將資源狀態推進到特定部署階段，讓子管線測試從正確的起點開始

### 為什麼需要？

子管線的隔離測試需要從特定部署階段開始。例如：
- **InstallWordPressPipeline** 測試需要網站已完成 `PROVISION_INFRASTRUCTURE`
- **ConfigureDNSPipeline** 測試需要網站已完成 `CONFIGURE_WORDPRESS`

```gherkin
Background:
  Given user "Alice" authenticates successfully
  And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"      ← Setup Given
  And 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE  ← Prerequisite Given
```

### 實作流程

1. **從 context.ids 查找動態 ID**
2. **根據目標步驟，依序呼叫 Domain Services** 推進狀態
3. **不儲存結果到 context.last_result**（這是 Given，不是 When）

### 範例

```gherkin
Given 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE
```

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

**注意**：某些 Services 可能需要額外參數（如 `provision_infrastructure` 需要 cpu, memory 等）。
實作時需查看各 Service 的 `execute()` 簽名，提供合理的預設值。

---

## Pattern C: Global State Given（全域 Fake 狀態設定）

### 識別規則
- 語句**不包含**「已建立的」或任何資源名稱
- 描述全域基礎設施或外部服務的可用性狀態
- 常見句型（非窮舉）：
  - 「共享 MySQL 狀態為 "unavailable"」
  - 「Docker Engine 狀態為 "unavailable"」
  - 「Cloudflare API 狀態為 "auth_failed"」
  - 「Cloudflare Tunnel 狀態為 "unavailable"」
  - 「共享 Nginx 狀態為 "unavailable"」
  - 「WordPress 容器健康檢查狀態為 "failing"」

### 為什麼需要？

子管線的失敗場景需要模擬全域基礎設施故障。這些狀態是全域的（不屬於某個特定網站），因此 Gherkin 語句不帶資源名稱。

### 實作流程

1. **從 Gherkin 參數取得狀態值**
2. **查看對應的 Fake 類別**，找到全域狀態設定方法
3. **直接呼叫 context.external 的 Fake 方法**（不需 ID 查找）

### 範例

```gherkin
Given 共享 MySQL 狀態為 "unavailable"
```

```python
from behave import given


@given('共享 MySQL 狀態為 "{status}"')
def step_impl(context, status):
    """[事件風暴部位: Global State Given - MySQL Availability]"""
    context.external.mysql.set_available(status != "unavailable")
```

```gherkin
Given Docker Engine 狀態為 "unavailable"
```

```python
@given('Docker Engine 狀態為 "{status}"')
def step_impl(context, status):
    context.external.docker.set_available(status != "unavailable")
```

```gherkin
Given Cloudflare API 狀態為 "auth_failed"
```

```python
@given('Cloudflare API 狀態為 "{status}"')
def step_impl(context, status):
    context.external.dns.set_api_status(status)
```

---

## Critical Rules

### R1: 必須從 context.ids 查找 ID（Pattern A、B）
Pattern C 不需要。

```python
# ✅ 正確
website_id = context.ids.get(website_name)

# ❌ 錯誤
website_id = "WEB-001"
```

### R2: 找不到 ID 時 raise ValueError（Pattern A、B）

```python
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")
```

### R3: 參考既有 Fake 實作（Pattern A、C）
不要猜測 Fake API。先查看對應 Fake 類別或既有 System-Actor Step 的實際方法。

```python
# ✅ 正確：查看既有 Step 怎麼呼叫，然後複製
context.external.wordpress.set_db_status(website.subdomain, status)

# ❌ 錯誤：猜測 Fake API
context.external.database.set_status(website_id, status)  # 可能不存在
```

### R4: 需要 DB 查詢時使用 Repository（Pattern A）

```python
# ✅ 正確：使用 Repository
website = context.repos.website.find_by_id(website_id)

# ❌ 錯誤：直接用 Session
website = context.db_session.query(Website).filter_by(id=website_id).first()
```

### R5: Prerequisite Given 使用 context.services（Pattern B）
Pattern B 是唯一在 Given 中呼叫 Services 的例外——因為它的目的是推進狀態，不是設定 Fake。

```python
# Pattern B：✅ 合理（推進部署狀態）
context.services.start_deployment.execute(website_id=website_id)

# Pattern A、C：❌ 不應在 Given 中呼叫 Service
context.services.provision_infrastructure.execute(website_id)
```

### R6: Prerequisite Given 不儲存結果（Pattern B）
Pattern B 是 Given（前置條件），不是 When（被測試的動作）。

```python
# ✅ 正確：直接呼叫，不存結果
service.execute(website_id=website_id)

# ❌ 錯誤：像 Bridge-Command 一樣存結果
context.last_result = service.execute(...)
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator_given/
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

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 2.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
