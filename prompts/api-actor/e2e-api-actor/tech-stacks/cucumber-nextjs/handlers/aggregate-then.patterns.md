# Aggregate-Then-Handler Patterns (TypeScript + Cucumber-js + Prisma)

> 本檔案包含 Aggregate-Then-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/Aggregate-Then-Handler.core.md`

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

### Pattern 1: 驗證網站狀態

```gherkin
And 網站 "WEB-001" 的 status 應為 "ACTIVE"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的 status 應為 {string}', async function (this: CustomWorld, websiteId: string, expectedStatus: string) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });

  assert.ok(website, `找不到網站 ${websiteId}`);
  assert.strictEqual(
    website.status,
    expectedStatus,
    `預期狀態 ${expectedStatus}，實際 ${website.status}`,
  );
});
```

### Pattern 2: 驗證 Aggregate 存在

```gherkin
And 網站 "WEB-001" 應存在
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 應存在', async function (this: CustomWorld, websiteId: string) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });
  assert.ok(website, `網站 ${websiteId} 應該存在但找不到`);
});
```

### Pattern 3: 驗證 Aggregate 不存在

```gherkin
And 網站 "WEB-001" 應不存在
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 應不存在', async function (this: CustomWorld, websiteId: string) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });
  assert.strictEqual(website, null, `網站 ${websiteId} 不應該存在但找到了`);
});
```

### Pattern 4: 驗證多個屬性（DataTable）

```gherkin
And 網站 "WEB-001" 的資訊應為：
  | field  | value   |
  | name   | My Blog |
  | status | ACTIVE  |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的資訊應為：', async function (this: CustomWorld, websiteId: string, table: DataTable) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });
  assert.ok(website, `找不到網站 ${websiteId}`);

  const rows = table.hashes();
  for (const row of rows) {
    const field = row['field'];
    const expectedValue = row['value'];
    const actualValue = (website as Record<string, unknown>)[field];

    assert.strictEqual(
      String(actualValue),
      expectedValue,
      `網站 ${websiteId} 的 ${field} 預期 ${expectedValue}，實際 ${actualValue}`,
    );
  }
});
```

---

## Critical Rules（程式碼範例）

### R1: 使用 Prisma 查詢

```typescript
// ✅ 正確：使用 Prisma
const website = await this.prisma.website.findUnique({ where: { id: websiteId } });

// ❌ 錯誤：使用原始 SQL
const website = await this.prisma.$queryRaw`SELECT * FROM websites WHERE ...`;
```

### R3: 驗證 Aggregate 存在性

```typescript
// ✅ 正確：先檢查存在
const website = await this.prisma.website.findUnique({ where: { id: websiteId } });
assert.ok(website, `找不到網站 ${websiteId}`);
assert.strictEqual(website.status, 'ACTIVE');
```

### R6: Assert 訊息要清晰

```typescript
// ✅ 正確：清晰的訊息
assert.strictEqual(
  website.status,
  expectedStatus,
  `預期狀態 ${expectedStatus}，實際 ${website.status}`,
);

// ❌ 錯誤：沒有訊息
assert.strictEqual(website.status, expectedStatus);
```

### R8: 從資料庫查詢，不使用 API response

```typescript
// ✅ 正確：從資料庫查詢
const website = await this.prisma.website.findUnique({ where: { id: websiteId } });

// ❌ 錯誤：使用 HTTP response
const data = await this.lastResponse!.json();
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── aggregate-then/
    ├── website-status.ts
    ├── website-exists.ts
    └── website-info.ts
```

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
