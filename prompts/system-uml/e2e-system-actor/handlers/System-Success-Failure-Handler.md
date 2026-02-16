# Success-Failure-Handler (System-Actor E2E Behave Version)

## Trigger
Then 語句描述**操作的成功或失敗結果**（驗證是否拋出異常）

**識別規則**:
- 明確描述操作結果（成功/失敗）
- 常見句型：「操作成功」「操作失敗」「執行成功」「執行失敗」

**通用判斷**: 如果 Then 只關注操作是否成功（無異常）或失敗（拋出異常），就使用此 Handler

## Task
從 context.last_error 判斷操作是否成功

## Key Difference（與 User-Actor 的差異）

| 面向 | User-Actor | System-Actor |
|------|-----------|-------------|
| 成功判斷 | HTTP status code 2XX | context.last_error is None |
| 失敗判斷 | HTTP status code 4XX | context.last_error is not None |
| 資料來源 | context.last_response | context.last_error |

## E2E 特色
- 從 context.last_error 取得異常（由 System-Command-Handler 儲存）
- 成功：context.last_error is None（Service 執行無異常）
- 失敗：context.last_error is not None（Service 拋出異常）
- 不涉及 HTTP status code

---

## Pattern 1: 操作成功 (Python Behave)

```gherkin
When 系統為網站 "WEB-001" 設定 DNS
Then 操作成功
```

```python
from behave import then


@then("操作成功")
def step_impl(context):
    assert context.last_error is None, \
        f"預期操作成功，但拋出例外：{type(context.last_error).__name__}: {context.last_error}"
```

---

## Pattern 2: 操作失敗 (Python Behave)

```gherkin
When 系統為網站 "WEB-002" 安裝 WordPress
Then 操作失敗
```

```python
from behave import then


@then("操作失敗")
def step_impl(context):
    assert context.last_error is not None, \
        "預期操作失敗（拋出例外），但操作成功完成"
```

---

## Complete Examples

### Example 1: 成功場景

```gherkin
Feature: ProvisionInfrastructure

Rule: 後置（狀態）- 應記錄一筆 DeploymentLog

  Example: 配置基礎設施成功後記錄部署日誌
    When 系統為網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
    Then 操作成功
    And 網站 "WEB-001" 的部署日誌應包含：
      | stepName                 | status    |
      | PROVISION_INFRASTRUCTURE | completed |
```

```python
# ${STEP_DEFINITIONS_DIR}/common_then/success.py

from behave import then


@then("操作成功")
def step_impl(context):
    assert context.last_error is None, \
        f"預期操作成功，但拋出例外：{type(context.last_error).__name__}: {context.last_error}"
```

### Example 2: 失敗場景

```gherkin
Feature: InstallWordPress

Rule: 前置（狀態）- ProvisionInfrastructure 步驟必須已完成

  Example: 前一步驟未完成時無法安裝 WordPress
    Given 系統中有以下網站：
      | websiteId | siteName | status    | subdomain    |
      | WEB-002   | New Site | DEPLOYING | new-site-456 |
    When 系統為網站 "WEB-002" 安裝 WordPress
    Then 操作失敗
```

```python
# ${STEP_DEFINITIONS_DIR}/common_then/failure.py

from behave import then


@then("操作失敗")
def step_impl(context):
    assert context.last_error is not None, \
        "預期操作失敗（拋出例外），但操作成功完成"
```

---

## Critical Rules

### R1: 從 context.last_error 判斷
不使用 HTTP response，使用 context.last_error。

```python
# ✅ 正確：使用 context.last_error
assert context.last_error is None

# ❌ 錯誤：使用 HTTP response
response = context.last_response
assert response.status_code in [200, 201, 204]
```

### R2: 成功 = 無異常
操作成功時，context.last_error 應為 None。

```python
# ✅ 正確
assert context.last_error is None, \
    f"預期成功，但拋出例外：{context.last_error}"
```

### R3: 失敗 = 有異常
操作失敗時，context.last_error 應不為 None。

```python
# ✅ 正確
assert context.last_error is not None, \
    "預期失敗，但操作成功"
```

### R4: 提供清晰的錯誤訊息
assert 失敗時提供清晰的訊息，包含異常類型和訊息。

```python
# ✅ 正確：包含異常資訊
assert context.last_error is None, \
    f"預期成功，但拋出例外：{type(context.last_error).__name__}: {context.last_error}"

# ❌ 錯誤：沒有訊息
assert context.last_error is None
```

### R5: 不在 Success-Failure-Handler 中驗證資料狀態
只判斷成功或失敗，不驗證資料庫內容（那是 Aggregate-Then-Handler 的工作）。

```python
# ✅ 正確：只判斷成功/失敗
assert context.last_error is None

# ❌ 錯誤：同時驗證資料
assert context.last_error is None
deployment = repo.find_by_website_id(...)  # 不應在此 handler 中查詢
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── common_then/
    ├── success.py      # @then("操作成功")
    └── failure.py      # @then("操作失敗")
```

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
