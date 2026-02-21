# ReadModel-Then-Handler Patterns (TypeScript + Cucumber-js + Next.js)

> 本檔案包含 ReadModel-Then-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/ReadModel-Then-Handler.core.md`

---

## Import Patterns

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';
```

---

## Pattern Examples

### 驗證單一記錄

```gherkin
And 查詢結果的 name 應為 "My Blog"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('查詢結果的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expectedValue: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();

  const actualValue = data[field];
  assert.strictEqual(
    String(actualValue),
    expectedValue,
    `預期 ${field} 為 ${expectedValue}，實際 ${actualValue}`,
  );
});
```

### 驗證列表長度

```gherkin
And 查詢結果應包含 3 個網站
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('查詢結果應包含 {int} 個網站', async function (this: CustomWorld, count: number) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();

  const items = Array.isArray(data) ? data : data.items ?? [];
  assert.strictEqual(
    items.length,
    count,
    `預期 ${count} 個網站，實際 ${items.length} 個`,
  );
});
```

### 驗證列表中的物件

```gherkin
And 第 1 個網站的 name 應為 "My Blog"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('第 {int} 個網站的 {word} 應為 {string}', async function (this: CustomWorld, index: number, field: string, expectedValue: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();

  const items = Array.isArray(data) ? data : data.items ?? [];
  const actualIndex = index - 1; // 1-based → 0-based
  assert.ok(actualIndex < items.length, `沒有第 ${index} 個網站`);

  const actualValue = items[actualIndex][field];
  assert.strictEqual(
    String(actualValue),
    expectedValue,
    `第 ${index} 個網站的 ${field} 預期 ${expectedValue}，實際 ${actualValue}`,
  );
});
```

### 驗證空結果

```gherkin
And 查詢結果應為空列表
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('查詢結果應為空列表', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();

  const items = Array.isArray(data) ? data : data.items ?? [];
  assert.strictEqual(items.length, 0, `預期空列表，實際有 ${items.length} 個項目`);
});
```

### 驗證錯誤訊息

```gherkin
And 錯誤訊息應為 "Website not found"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('錯誤訊息應為 {string}', async function (this: CustomWorld, message: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();

  const actualMessage = data.message ?? data.error?.message ?? data.detail;
  assert.strictEqual(
    actualMessage,
    message,
    `預期錯誤訊息 '${message}'，實際 '${actualMessage}'`,
  );
});
```

### 驗證 DataTable

```gherkin
And 查詢結果應包含以下網站：
  | name    | status |
  | My Blog | ACTIVE |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('查詢結果應包含以下網站：', async function (this: CustomWorld, table: DataTable) {
  assert.ok(this.lastResponse, '沒有可用的 response');
  const data = await this.lastResponse.json();
  const items = Array.isArray(data) ? data : data.items ?? [];

  const expectedRows = table.hashes();
  assert.strictEqual(
    items.length,
    expectedRows.length,
    `預期 ${expectedRows.length} 筆，實際 ${items.length} 筆`,
  );

  for (let i = 0; i < expectedRows.length; i++) {
    const expected = expectedRows[i];
    const actual = items[i];
    for (const [field, value] of Object.entries(expected)) {
      assert.strictEqual(
        String(actual[field]),
        value,
        `第 ${i + 1} 筆的 ${field} 預期 ${value}，實際 ${actual[field]}`,
      );
    }
  }
});
```

---

## Critical Rules（程式碼範例）

### R1: 使用 When 中的 response

```typescript
// ✅ 正確：使用 this.lastResponse
const data = await this.lastResponse!.json();
assert.strictEqual(data.name, 'My Blog');

// ❌ 錯誤：重新調用 API
const response = await fetch(...);
```

### R2: 只驗證 Gherkin 提到的欄位

```typescript
// Gherkin: And 查詢結果的 name 應為 "My Blog"

// ✅ 正確：只驗證 name
assert.strictEqual(data.name, 'My Blog');

// ❌ 錯誤：驗證額外的欄位
assert.strictEqual(data.name, 'My Blog');
assert.ok(data.createdAt); // Gherkin 沒提到
```

### R7: 使用 response.json() 解析 JSON

```typescript
// ✅ 正確：使用 response.json()
const data = await this.lastResponse!.json();

// ❌ 錯誤：手動解析
const text = await this.lastResponse!.text();
const data = JSON.parse(text);
```

### R8: 從 API response 驗證，不查詢資料庫

```typescript
// ✅ 正確：驗證 API response
const data = await this.lastResponse!.json();
assert.strictEqual(data.status, 'ACTIVE');

// ❌ 錯誤：查詢資料庫（這是 Aggregate-Then-Handler 的工作）
const website = await this.prisma.website.findUnique({ ... });
```

### R9: Assert 訊息要清晰

```typescript
// ✅ 正確：清晰的訊息
assert.strictEqual(data.name, expectedName, `預期 ${expectedName}，實際 ${data.name}`);

// ❌ 錯誤：沒有訊息
assert.strictEqual(data.name, expectedName);
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── readmodel-then/
    ├── website-list.ts
    ├── website-detail.ts
    └── error-message.ts
```

---

**適用框架**：TypeScript + Cucumber-js + Next.js (App Router)
