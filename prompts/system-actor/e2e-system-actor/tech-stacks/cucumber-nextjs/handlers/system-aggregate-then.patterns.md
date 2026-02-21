# Aggregate-Then-Handler Patterns (TypeScript + cucumber-js)

> 本檔案包含 System-Aggregate-Then-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-Aggregate-Then-Handler.core.md`

---

## Import Patterns

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';
```

---

## Pattern Examples

### Pattern 1: 驗證部署進度

```gherkin
And 網站 "WEB-001" 的 progressPercentage 應為 25
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的 progressPercentage 應為 {int}', async function (this: CustomWorld, websiteId: string, progress: number) {
  const deployment = await this.prisma.deployment.findFirst({
    where: { websiteId },
  });

  assert.ok(deployment, `找不到網站 ${websiteId} 的部署記錄`);
  assert.strictEqual(
    deployment.progressPercentage,
    progress,
    `預期進度 ${progress}%，實際 ${deployment.progressPercentage}%`,
  );
});
```

### Pattern 2: 驗證網站狀態

```gherkin
And 網站 "WEB-001" 的 status 應為 "ACTIVE"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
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

### Pattern 3: 驗證部署日誌（DataTable）

```gherkin
And 網站 "WEB-001" 的部署日誌應包含：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的部署日誌應包含：', async function (this: CustomWorld, websiteId: string, table: DataTable) {
  const deployment = await this.prisma.deployment.findFirst({
    where: { websiteId },
  });
  assert.ok(deployment, `找不到網站 ${websiteId} 的部署記錄`);

  const logs = await this.prisma.deploymentLog.findMany({
    where: { deploymentId: deployment.id },
  });

  const statusMapping: Record<string, string> = {
    completed: 'COMPLETED',
    running: 'RUNNING',
    failed: 'FAILED',
  };

  const rows = table.hashes();
  for (const row of rows) {
    const expectedStep = row['stepName'];
    const expectedStatus = statusMapping[row['status']] ?? row['status'];

    const matchingLog = logs.find((l) => l.stepName === expectedStep);
    assert.ok(matchingLog, `找不到步驟 ${expectedStep} 的部署日誌`);
    assert.strictEqual(
      matchingLog.status,
      expectedStatus,
      `步驟 ${expectedStep} 預期狀態 ${expectedStatus}，實際 ${matchingLog.status}`,
    );
  }
});
```

### Pattern 4: 驗證欄位已設定（NOT NULL）

```gherkin
And 網站 "WEB-001" 的 WordPress 管理員資訊應已設定：
  | field           | set  |
  | wpAdminUser     | true |
  | wpAdminPassword | true |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的 WordPress 管理員資訊應已設定：', async function (this: CustomWorld, websiteId: string, table: DataTable) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });
  assert.ok(website, `找不到網站 ${websiteId}`);

  const fieldMapping: Record<string, string> = {
    wpAdminUser: 'wpAdminUser',
    wpAdminPassword: 'wpAdminPassword',
  };

  const rows = table.hashes();
  for (const row of rows) {
    const fieldName = row['field'];
    const shouldBeSet = row['set'] === 'true';
    const dbField = fieldMapping[fieldName] ?? fieldName;

    const actualValue = (website as Record<string, unknown>)[dbField];
    if (shouldBeSet) {
      assert.ok(
        actualValue != null,
        `欄位 ${fieldName} 預期已設定，但為 null/undefined`,
      );
    } else {
      assert.strictEqual(
        actualValue,
        null,
        `欄位 ${fieldName} 預期未設定，但為 ${actualValue}`,
      );
    }
  }
});
```

### Pattern 5: 驗證 URL 資訊已設定

```gherkin
And 網站 "WEB-001" 的 URL 資訊應已設定：
  | field        | set  |
  | wordpressUrl | true |
  | wpAdminUrl   | true |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的 URL 資訊應已設定：', async function (this: CustomWorld, websiteId: string, table: DataTable) {
  const website = await this.prisma.website.findUnique({
    where: { id: websiteId },
  });
  assert.ok(website, `找不到網站 ${websiteId}`);

  const fieldMapping: Record<string, string> = {
    wordpressUrl: 'wordpressUrl',
    wpAdminUrl: 'wpAdminUrl',
  };

  const rows = table.hashes();
  for (const row of rows) {
    const fieldName = row['field'];
    const shouldBeSet = row['set'] === 'true';
    const dbField = fieldMapping[fieldName] ?? fieldName;

    const actualValue = (website as Record<string, unknown>)[dbField];
    if (shouldBeSet) {
      assert.ok(
        actualValue != null,
        `欄位 ${fieldName} 預期已設定，但為 null/undefined`,
      );
    }
  }
});
```

### Pattern 6: 驗證時間戳已設定

```gherkin
And 網站 "WEB-001" 的 deploymentCompletedAt 應已設定
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('網站 {string} 的 deploymentCompletedAt 應已設定', async function (this: CustomWorld, websiteId: string) {
  const deployment = await this.prisma.deployment.findFirst({
    where: { websiteId },
  });
  assert.ok(deployment, `找不到網站 ${websiteId} 的部署記錄`);
  assert.ok(
    deployment.completedAt != null,
    `部署完成時間預期已設定，但為 null`,
  );
});
```

---

## Query Strategy 範例

### 以 websiteId 查詢部署

```typescript
const deployment = await this.prisma.deployment.findFirst({
  where: { websiteId: 'WEB-001' },
});
```

### 鏈式查詢（先查父 Aggregate，再查子 Aggregate）

```typescript
const deployment = await this.prisma.deployment.findFirst({
  where: { websiteId },
});
const logs = await this.prisma.deploymentLog.findMany({
  where: { deploymentId: deployment!.id },
});
```

---

## World 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `this.prisma` | 取得 Prisma Client | `await this.prisma.website.findUnique(...)` |
| `table.hashes()` | 讀取 Gherkin DataTable | `const rows = table.hashes()` |

---

## 常用驗證技巧

### 動態取得欄位值

```typescript
const actualValue = (website as Record<string, unknown>)[dbField];
```

### assert 訊息

```typescript
assert.strictEqual(
  deployment.progressPercentage,
  progress,
  `預期進度 ${progress}%，實際 ${deployment.progressPercentage}%`,
);
```

### DataTable 逐列驗證

```typescript
const rows = table.hashes();
for (const row of rows) {
  const expectedStep = row['stepName'];
  const matchingLog = logs.find((l) => l.stepName === expectedStep);
  assert.ok(matchingLog, `找不到步驟 ${expectedStep}`);
}
```

---

## Critical Rules（程式碼範例）

### R1: 使用 Prisma 查詢

```typescript
// ✅ 正確：使用 Prisma
const deployment = await this.prisma.deployment.findFirst({
  where: { websiteId },
});

// ❌ 錯誤：使用原始 SQL
const deployment = await this.prisma.$queryRaw`SELECT * FROM deployments WHERE ...`;
```

### R3: 驗證 Aggregate 存在性

```typescript
// ✅ 正確：先檢查存在
const deployment = await this.prisma.deployment.findFirst({ where: { websiteId } });
assert.ok(deployment, `找不到部署記錄`);
assert.strictEqual(deployment.progressPercentage, 25);
```

### R6: Assert 訊息要清晰

```typescript
// ✅ 正確：清晰的訊息
assert.strictEqual(
  deployment.progressPercentage,
  progress,
  `預期進度 ${progress}%，實際 ${deployment.progressPercentage}%`,
);

// ❌ 錯誤：沒有訊息
assert.strictEqual(deployment.progressPercentage, progress);
```

### R7: 不使用 this.lastResult

```typescript
// ✅ 正確：從資料庫查詢
const deployment = await this.prisma.deployment.findFirst({ where: { websiteId } });

// ❌ 錯誤：使用 HTTP response
const response = this.lastResult;
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── aggregate-then/
    ├── deployment-progress.ts
    ├── deployment-log-contains.ts
    ├── website-status.ts
    ├── website-credentials.ts
    ├── website-urls.ts
    └── deployment-completed-at.ts
```

---

**文件版本**：System-Actor E2E cucumber-js Version 1.0
**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
