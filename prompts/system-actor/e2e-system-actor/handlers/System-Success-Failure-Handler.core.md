# Success-Failure-Handler (System-Actor E2E Core)

## Trigger
Then 語句描述**操作的成功或失敗結果**（驗證是否拋出異常）

**識別規則**:
- 明確描述操作結果（成功/失敗）
- 常見句型：「操作成功」「操作失敗」「執行成功」「執行失敗」

**通用判斷**: 如果 Then 只關注操作是否成功（無異常）或失敗（拋出異常），就使用此 Handler

## Task
從 shared context error slot 判斷操作是否成功

## Key Difference（與 User-Actor 的差異）

| 面向 | User-Actor | System-Actor |
|------|-----------|-------------|
| 成功判斷 | HTTP status code 2XX | shared context error slot 為空 |
| 失敗判斷 | HTTP status code 4XX | shared context error slot 不為空 |
| 資料來源 | HTTP response | shared context error slot |

## E2E 特色
- 從 shared context error slot 取得異常（由 System-Command-Handler 儲存）
- 成功：error slot 為空（Service 執行無異常）
- 失敗：error slot 不為空（Service 拋出異常）
- 不涉及 HTTP status code

---

## Pattern 1: 操作成功

```gherkin
When 系統為網站 "WEB-001" 設定 DNS
Then 操作成功
```

驗證 error slot 為空。若不為空，assertion message 應包含異常類型與訊息。

---

## Pattern 2: 操作失敗

```gherkin
When 系統為網站 "WEB-002" 安裝 WordPress
Then 操作失敗
```

驗證 error slot 不為空。若為空，assertion message 應說明「預期失敗但操作成功完成」。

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

成功 step 放在獨立檔案中（common_then 目錄下的 success 檔案），供所有 feature 共用。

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

失敗 step 放在獨立檔案中（common_then 目錄下的 failure 檔案），供所有 feature 共用。

---

## Critical Rules

### R1: 從 error slot 判斷
不使用 HTTP response，使用 shared context error slot。

### R2: 成功 = 無異常
操作成功時，error slot 應為空。

### R3: 失敗 = 有異常
操作失敗時，error slot 應不為空。

### R4: 提供清晰的錯誤訊息
assert 失敗時提供清晰的訊息，包含異常類型和訊息。

### R5: 不在 Success-Failure-Handler 中驗證資料狀態
只判斷成功或失敗，不驗證資料庫內容（那是 Aggregate-Then-Handler 的工作）。

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── common_then/
    ├── success file      # 操作成功 step
    └── failure file      # 操作失敗 step
```

---

## Code Patterns

> See: `tech-stacks/${TECH_STACK}/handlers/system-success-failure.patterns.md`
>
> Read that file for framework-specific code examples and implementation details.
