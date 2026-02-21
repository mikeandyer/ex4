# Success-Failure-Handler Patterns (behave-python)

## Import Pattern

```python
from behave import then
```

---

## Pattern 1: 操作成功 (Python Behave)

```python
from behave import then


@then("操作成功")
def step_impl(context):
    assert context.last_error is None, \
        f"預期操作成功，但拋出例外：{type(context.last_error).__name__}: {context.last_error}"
```

---

## Pattern 2: 操作失敗 (Python Behave)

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

## Critical Rules — Code Examples

### R1: 從 context.last_error 判斷

```python
# ✅ 正確：使用 context.last_error
assert context.last_error is None

# ❌ 錯誤：使用 HTTP response
response = context.last_response
assert response.status_code in [200, 201, 204]
```

### R2: 成功 = 無異常

```python
# ✅ 正確
assert context.last_error is None, \
    f"預期成功，但拋出例外：{context.last_error}"
```

### R3: 失敗 = 有異常

```python
# ✅ 正確
assert context.last_error is not None, \
    "預期失敗，但操作成功"
```

### R4: 提供清晰的錯誤訊息

```python
# ✅ 正確：包含異常資訊
assert context.last_error is None, \
    f"預期成功，但拋出例外：{type(context.last_error).__name__}: {context.last_error}"

# ❌ 錯誤：沒有訊息
assert context.last_error is None
```

### R5: 不在 Success-Failure-Handler 中驗證資料狀態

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
