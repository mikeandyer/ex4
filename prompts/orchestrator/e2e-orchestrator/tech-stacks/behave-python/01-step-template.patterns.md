# 01 Step Templates — Code Patterns (behave-python)

> 對應核心文件：`01-Orchestrator-Step-Templates.core.md`

## 掃描現有 Step Definitions

```bash
# 列出所有現有的 Step Definition 檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.py"

# 搜尋所有已定義的 step patterns
grep -r "@given\|@when\|@then" ${STEP_DEFINITIONS_DIR}/
```

## Behave Step Definition 語法

### R5: 使用 Behave 原生語法
使用 `from behave import given, when, then`，不使用 `parsers.parse()`。

### R8: 註冊新 Step Definition 到 `__init__.py`
每個新建的 Bridge Step 檔案必須在 `${STEP_DEFINITIONS_DIR}/__init__.py` 中註冊。
加入對應的 import 區塊（Orchestrator Commands / Orchestrator Given / Orchestrator Query）。

### R9: 目錄初始化
新建的目錄（`orchestrator_commands/`、`orchestrator_given/`、`orchestrator_then/`、`orchestrator_query/`）需要建立 `__init__.py`。

---

## Pattern 1.1: Bridge Given 樣板

```python
@given('已建立的網站 "{website_name}" 的基礎設施狀態為 "{status}"')
def step_impl(context, website_name, status):
    """
    TODO: [事件風暴部位: Bridge Given - Infrastructure State]
    TODO: 參考 Bridge-Given-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 設定 context.external.infrastructure 的 Fake 狀態
    """
    pass
```

## Pattern 1.2: Setup Given 樣板

```python
@given('使用者 "{user_name}" 已建立網站，名稱 "{name}"，產業 "{industry}"')
def step_impl(context, user_name, name, industry):
    """
    TODO: [事件風暴部位: Setup Given - Direct Website Creation]
    TODO: 取得 user_id（從 context.ids[user_name] 或 context 認證資訊）
    TODO: 直接呼叫 WebsiteService.create_website()（不透過 API，不觸發自動部署）
    TODO: 將 website.id 存入 context.ids[name]
    """
    pass
```

## Pattern 1.3: Prerequisite Given 樣板

```python
@given('已建立的網站 "{website_name}" 已完成部署前置步驟至 {target_step}')
def step_impl(context, website_name, target_step):
    """
    TODO: [事件風暴部位: Prerequisite Given - Advance Deployment State]
    TODO: 參考 Bridge-Given-Handler.md Pattern B 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 依序呼叫 Domain Services 推進狀態至 target_step
    """
    pass
```

## Pattern 1.4: Global State Given 樣板

```python
@given('共享 MySQL 狀態為 "{status}"')
def step_impl(context, status):
    """
    TODO: [事件風暴部位: Global State Given - MySQL Availability]
    TODO: 參考 Bridge-Given-Handler.md Pattern C 實作
    TODO: 設定 context.external.mysql 的全域 Fake 狀態
    """
    pass
```

## Pattern 2.1: Bridge Command 樣板

```python
@when('系統對已建立的網站 "{website_name}" 執行部署流程，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_name, cpu, memory, storage, infra_type):
    """
    TODO: [事件風暴部位: Orchestrator Command - DeploymentPipeline]
    TODO: 參考 Bridge-Command-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 呼叫 context.services.deployment_pipeline.execute()
    """
    pass
```

## Pattern 2.2: Bridge Query 樣板

```python
@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """
    TODO: [事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]
    TODO: 參考 Bridge-Query-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 呼叫 context.api_client.get() 查詢 API
    """
    pass
```

## Pattern 3.1: Error Message Then 樣板

```python
@then('操作失敗，錯誤訊息包含 "{expected_message}"')
def step_impl(context, expected_message):
    """
    TODO: [事件風暴部位: Error Message Then - Operation Failure with Message]
    TODO: 參考 Success-Failure-Handler.md 實作（擴展版本）
    TODO: 驗證 context.last_error is not None
    TODO: 驗證 str(context.last_error) 包含 expected_message
    """
    pass
```

## Pattern 3.2: Bridge Aggregate Then — 非空值驗證 樣板

```python
@then('已建立的網站 "{website_name}" 的 {field_name} 應為非空值')
def step_impl(context, website_name, field_name):
    """
    TODO: [事件風暴部位: Bridge Aggregate Then - Non-null Verification]
    TODO: 參考 Aggregate-Then-Handler.md 實作（Bridge 版本）
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 使用 Repository 查詢 DB
    TODO: camelCase → snake_case 映射後 assert not None
    """
    pass
```

## Pattern 3.3: Bridge Aggregate Then — 精確值驗證 樣板

```python
@then('已建立的網站 "{website_name}" 的 {field_name} 應為 "{expected_value}"')
def step_impl(context, website_name, field_name, expected_value):
    """
    TODO: [事件風暴部位: Bridge Aggregate Then - Exact Value Verification]
    TODO: 參考 Aggregate-Then-Handler.md 實作（Bridge 版本）
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 使用 Repository 查詢 DB
    TODO: camelCase → snake_case 映射後 assert == expected_value
    """
    pass
```

---

## Output 檔案結構

```
${STEP_DEFINITIONS_DIR}/
├── orchestrator_commands/                # Bridge Command Steps
│   ├── __init__.py
│   ├── deployment_pipeline.py            # @when('系統對已建立的網站 "..." 執行部署流程...')
│   ├── install_wordpress_pipeline.py     # @when('系統對已建立的網站 "..." 執行 InstallWordPress 子管線')
│   └── configure_dns_pipeline.py         # @when('系統對已建立的網站 "..." 執行 ConfigureDNS 子管線')
├── orchestrator_given/                   # Setup + Bridge + Prerequisite + Global State
│   ├── __init__.py
│   ├── setup_website.py                  # Setup Given: 直接建立網站
│   ├── prerequisite_deployment_step.py   # Prerequisite Given: 推進部署階段
│   ├── infrastructure_status.py          # Pattern A: 基礎設施狀態
│   ├── dns_record_conflict.py            # Pattern A: DNS 記錄衝突
│   ├── nginx_route_conflict.py           # Pattern A: Nginx 路由衝突
│   ├── dns_access_status.py              # Pattern A: DNS 存取驗證狀態
│   ├── mysql_global_status.py            # Pattern C: MySQL 全域狀態
│   ├── docker_global_status.py           # Pattern C: Docker 全域狀態
│   ├── cloudflare_api_status.py          # Pattern C: Cloudflare API 狀態
│   ├── cloudflare_tunnel_status.py       # Pattern C: Cloudflare Tunnel 狀態
│   ├── nginx_global_status.py            # Pattern C: Nginx 全域狀態
│   └── wordpress_health_status.py        # Pattern C: WordPress 健康檢查狀態
├── orchestrator_then/                    # Bridge Aggregate Then Steps
│   ├── __init__.py
│   ├── bridge_aggregate_non_null.py      # @then('已建立的網站 "..." 的 X 應為非空值')
│   └── bridge_aggregate_exact.py         # @then('已建立的網站 "..." 的 X 應為 "Y"')
├── common_then/                          # (新增到既有目錄)
│   └── failure_with_message.py           # @then('操作失敗，錯誤訊息包含 "..."')
└── orchestrator_query/                   # Bridge Query Steps
    ├── __init__.py
    └── query_deployment_logs.py          # @when('查詢已建立的網站 "..." 的部署日誌')
```

## 已存在步驟對比範例

```
已存在的步驟（直接重用）:
- Given user "Alice" authenticates successfully     → aggregate_given/authenticate_user.py
- When user "Alice" creates a website...            → commands/create_website_with_details.py
- Then the operation succeeds                       → common_then/operation_succeeds.py
- And website "My Blog" status should be "..."      → aggregate_then/website_status.py
- Then 操作成功                                     → common_then/success.py
- When user "Alice" queries website "My Blog"       → query/query_website_by_name.py
- Then 回應中應包含：                                → readmodel_then/response_should_contain.py
- Then 日誌應包含：                                  → readmodel_then/log_should_contain.py

需要新增的步驟（Bridge Command）:
- When 系統對已建立的網站 "..." 執行部署流程...        → 需 Bridge-Command-Handler
- When 系統對已建立的網站 "..." 執行 InstallWordPress 子管線 → 需 Bridge-Command-Handler
- When 查詢已建立的網站 "..." 的部署日誌               → 需 Bridge-Query-Handler

需要新增的步驟（Setup / Prerequisite / Bridge Given）:
- Given 使用者 "..." 已建立網站，名稱 "..."，產業 "..."    → Setup Given
- Given 已建立的網站 "..." 已完成部署前置步驟至 ...         → Prerequisite Given（Pattern B）
- Given 已建立的網站 "..." 的基礎設施狀態為 "..."          → Bridge Given（Pattern A）

需要新增的步驟（Global State Given）:
- Given 共享 MySQL 狀態為 "..."                            → Global State Given（Pattern C）
- Given Docker Engine 狀態為 "..."                         → Global State Given（Pattern C）
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
