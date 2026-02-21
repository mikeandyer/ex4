# Success-Failure-Handler Patterns (TypeScript + Cucumber-js + Next.js)

> 本檔案包含 Success-Failure-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/Success-Failure-Handler.core.md`

---

## Import Pattern

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';
```

---

## Pattern 1: 操作成功

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('操作成功', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  assert.ok(
    [200, 201, 204].includes(this.lastResponse.status),
    `預期成功（2XX），實際 ${this.lastResponse.status}: ${await this.lastResponse.clone().text()}`,
  );
});
```

---

## Pattern 2: 操作失敗

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('操作失敗', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  assert.ok(
    this.lastResponse.status >= 400 && this.lastResponse.status < 500,
    `預期失敗（4XX），實際 ${this.lastResponse.status}: ${await this.lastResponse.clone().text()}`,
  );
});
```

---

## Complete Examples

### Example 1: 成功場景

```gherkin
Feature: 建立網站

Rule: 名稱不可為空

  Example: 成功建立網站
    Given 用戶 "Alice" 已登入
    When 用戶 "Alice" 建立網站，名稱為 "My Blog"
    Then 操作成功
    And 網站的 status 應為 "ACTIVE"
```

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/success.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('操作成功', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  assert.ok(
    [200, 201, 204].includes(this.lastResponse.status),
    `預期成功（2XX），實際 ${this.lastResponse.status}: ${await this.lastResponse.clone().text()}`,
  );
});
```

### Example 2: 失敗場景

```gherkin
Feature: 建立網站

Rule: 名稱不可為空

  Example: 名稱為空時建立失敗
    Given 用戶 "Alice" 已登入
    When 用戶 "Alice" 建立網站，名稱為 ""
    Then 操作失敗
```

```typescript
// ${STEP_DEFINITIONS_DIR}/common-then/failure.ts

import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('操作失敗', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  assert.ok(
    this.lastResponse.status >= 400 && this.lastResponse.status < 500,
    `預期失敗（4XX），實際 ${this.lastResponse.status}: ${await this.lastResponse.clone().text()}`,
  );
});
```

---

## Critical Rules（程式碼範例）

### R1: 從 this.lastResponse 取得 response

```typescript
// ✅ 正確：從 this.lastResponse 取得
assert.ok([200, 201, 204].includes(this.lastResponse!.status));

// ❌ 錯誤：重新調用 API
const response = await fetch(...);
assert.ok([200, 201, 204].includes(response.status));
```

### R2: 成功使用 2XX 範圍驗證

```typescript
// ✅ 正確：接受多個成功狀態碼
assert.ok([200, 201, 204].includes(this.lastResponse!.status));
```

### R3: 失敗使用 4XX 範圍驗證

```typescript
// ✅ 正確：驗證 4XX 範圍
assert.ok(
  this.lastResponse!.status >= 400 && this.lastResponse!.status < 500,
);
```

### R4: 提供清晰的錯誤訊息

```typescript
// ✅ 正確：包含 status code 和 response body
assert.ok(
  [200, 201, 204].includes(this.lastResponse!.status),
  `預期成功（2XX），實際 ${this.lastResponse!.status}: ${await this.lastResponse!.clone().text()}`,
);

// ❌ 錯誤：沒有訊息
assert.ok([200, 201, 204].includes(this.lastResponse!.status));
```

### R5: 不在 Success-Failure-Handler 中驗證 response 內容

```typescript
// ✅ 正確：只驗證 status code
assert.ok([200, 201, 204].includes(this.lastResponse!.status));

// ❌ 錯誤：驗證 response 內容
const data = await this.lastResponse!.json();
assert.strictEqual(data.name, 'My Blog'); // 這是 ReadModel-Then-Handler 的工作
```

### Response.clone() 注意事項

Response body 只能讀取一次。若後續步驟也需要讀取 body，使用 `clone()`：

```typescript
// ✅ 正確：使用 clone()
const text = await this.lastResponse!.clone().text();

// ❌ 錯誤：直接讀取（後續步驟的 .json() 會失敗）
const text = await this.lastResponse!.text();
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

**適用框架**：TypeScript + Cucumber-js + Next.js (App Router)
