# Bridge-Query-Handler (Orchestrator E2E Behave Version)

## Trigger
When 語句描述**查詢「已建立的」資源的資料**（透過 HTTP API）

**識別規則**：
- 語句中包含「已建立的」+ 資源名稱（而非 ID）
- 描述的是**查詢操作**（GET API），不是命令操作
- 常見句型（非窮舉）：
  - 「查詢已建立的網站 "..." 的部署日誌」
  - 「查詢已建立的網站 "..." 的詳細資料」

**通用判斷**：如果 When 是透過 HTTP API 查詢資料，且使用資源名稱（非 ID）來識別，就使用此 Handler

## 與既有 Query Step 的差異

| 面向 | 既有 Query Step | Bridge-Query-Handler |
|------|----------------|---------------------|
| ID 來源 | Gherkin 參數直接帶 ID 或名稱 | **context.ids[name] 查找動態 ID** |
| 典型用途 | User-Actor / System-Actor 測試 | **Orchestrator 測試（Background 後的查詢驗證）** |
| 步驟名稱 | `查詢網站 "WEB-001" 的部署日誌` | **`查詢已建立的網站 "My Blog" 的部署日誌`** |

**注意**：如果既有 Query Step 已使用 `context.ids[name]` 查找模式（如 `query_website_by_name.py`），
可以直接重用，不需要新增 Bridge-Query Step。**先檢查是否已存在可重用的步驟。**

## Task
從 context.ids 查找動態 ID → 呼叫既有 API → 儲存 response 到 context.last_response

---

## 實作流程

### 步驟

1. **從 Gherkin 參數取得資源名稱**（如 `website_name = "My Blog"`）
2. **從 context.ids 查找動態 ID**（如 `website_id = context.ids["My Blog"]`）
3. **若找不到 ID，raise ValueError**
4. **產生 JWT Token**（使用 `context.jwt_helper`）
5. **呼叫既有 API**（使用 `context.api_client`）
6. **儲存 response 到 context.last_response**

---

## Pattern Examples (Python Behave)

### Pattern 1: 查詢部署日誌

```gherkin
When 查詢已建立的網站 "My Blog" 的部署日誌
```

```python
from behave import when


@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 產生 JWT Token
    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    # 呼叫既有 API
    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs?type=deployment",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
```

### Pattern 2: 查詢網站詳細資料

```gherkin
When 查詢已建立的網站 "My Blog" 的詳細資料
```

```python
from behave import when


@when('查詢已建立的網站 "{website_name}" 的詳細資料')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDetail]"""

    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
```

---

## 重要：先檢查是否可以重用既有步驟

在建立 Bridge-Query Step 之前，**必須先檢查**是否已有可重用的 Query Step。

### 檢查清單

1. **`query_website_by_name.py`** — 是否已有 `When user "Alice" queries website "My Blog"` 步驟？
   - 如果有，且它已經使用 `context.ids[website_name]` 查找模式，就直接重用
   - Feature File 使用 `When user "Alice" queries website "My Blog"` 而非新建步驟

2. **`get_website_deployment_logs.py`** — 是否已有 `When 查詢網站 "WEB-001" 的部署日誌` 步驟？
   - 如果有，但它使用硬編碼 ID（不是 name 查找），則需要新建 Bridge 版本

### 決策規則

```
既有步驟使用 name → ID 查找模式？
  ├─ Yes → 直接重用，Feature File 使用既有步驟的 Gherkin pattern
  └─ No → 建立新的 Bridge-Query Step
```

---

## Critical Rules

### R1: 必須從 context.ids 查找 ID

```python
# ✅ 正確
website_id = context.ids.get(website_name)

# ❌ 錯誤
website_id = "WEB-001"
```

### R2: 使用 context.api_client 呼叫 API
Bridge-Query 透過 HTTP API 查詢（與 User-Actor 相同），不直接查 DB。

```python
# ✅ 正確：透過 API
response = context.api_client.get(f"/api/v1/websites/{website_id}")
context.last_response = response

# ❌ 錯誤：直接查 DB
website = context.repos.website.find_by_id(website_id)
```

### R3: 儲存到 context.last_response
Query 結果存入 `context.last_response`（不是 `context.last_result`），
讓既有的 ReadModel-Then Handler（如 `回應中應包含：`、`日誌應包含：`）可以驗證。

```python
# ✅ 正確
context.last_response = response

# ❌ 錯誤
context.last_result = response
```

### R4: 必須附帶 JWT Token
API 端點通常需要認證。

```python
# ✅ 正確：附帶 Token
user_id = context.ids.get("current_user", "USER-DEFAULT")
token = context.jwt_helper.generate_token(user_id=user_id)
response = context.api_client.get(url, headers={"Authorization": f"Bearer {token}"})
```

### R5: 優先重用既有 Query Steps
如果既有步驟已經實現了 name → ID 查找，不要重複建立。

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator_query/              # Orchestrator Bridge Query Steps
    ├── query_deployment_logs.py     # 查詢部署日誌
    └── query_website_detail.py      # 查詢網站詳情
```

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
