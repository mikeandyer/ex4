# Success-Failure-Handler Patterns (cucumber-nextjs)

## Import Pattern

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';
```

---

## Pattern 1: 操作成功 (TypeScript cucumber-js)

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('操作成功', async function (this: CustomWorld) {
  assert.strictEqual(
    this.lastError,
    null,
    `預期操作成功，但拋出例外：${this.lastError?.constructor.name}: ${this.lastError?.message}`,
  );
});
```

---

## Pattern 2: 操作失敗 (TypeScript cucumber-js)

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('操作失敗', async function (this: CustomWorld) {
  assert.notStrictEqual(
    this.lastError,
    null,
    '預期操作失敗（拋出例外），但操作成功完成',
  );
});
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

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/success.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('操作成功', async function (this: CustomWorld) {
  assert.strictEqual(
    this.lastError,
    null,
    `預期操作成功，但拋出例外：${this.lastError?.constructor.name}: ${this.lastError?.message}`,
  );
});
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

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/failure.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('操作失敗', async function (this: CustomWorld) {
  assert.notStrictEqual(
    this.lastError,
    null,
    '預期操作失敗（拋出例外），但操作成功完成',
  );
});
```

---

## Critical Rules — Code Examples

### R1: 從 this.lastError 判斷

```typescript
// ✅ 正確：使用 this.lastError
assert.strictEqual(this.lastError, null);

// ❌ 錯誤：使用 HTTP response
const response = this.lastResult;
assert.ok([200, 201, 204].includes((response as Response).status));
```

### R2: 成功 = 無異常

```typescript
// ✅ 正確
assert.strictEqual(
  this.lastError,
  null,
  `預期成功，但拋出例外：${this.lastError}`,
);
```

### R3: 失敗 = 有異常

```typescript
// ✅ 正確
assert.notStrictEqual(
  this.lastError,
  null,
  '預期失敗，但操作成功',
);
```

### R4: 提供清晰的錯誤訊息

```typescript
// ✅ 正確：包含異常資訊
assert.strictEqual(
  this.lastError,
  null,
  `預期成功，但拋出例外：${this.lastError?.constructor.name}: ${this.lastError?.message}`,
);

// ❌ 錯誤：沒有訊息
assert.strictEqual(this.lastError, null);
```

### R5: 不在 Success-Failure-Handler 中驗證資料狀態

```typescript
// ✅ 正確：只判斷成功/失敗
assert.strictEqual(this.lastError, null);

// ❌ 錯誤：同時驗證資料
assert.strictEqual(this.lastError, null);
const deployment = await this.prisma.deployment.findFirst({ ... }); // 不應在此 handler 中查詢
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── common-then/
    ├── success.ts      # Then('操作成功')
    └── failure.ts      # Then('操作失敗')
```

---

**文件版本**：System-Actor E2E cucumber-js Version 1.0
**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
