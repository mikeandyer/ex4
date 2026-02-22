# Aggregate-Given-Handler Patterns (TypeScript + cucumber-js)

> 本檔案包含 System-Aggregate-Given-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-Aggregate-Given-Handler.core.md`

---

## Import Patterns

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```

---

## Pattern Examples

### Pattern 1: 建立網站（DataTable）

```gherkin
Given 系統中有以下網站：
  | websiteId | siteName | industryTheme | status    | subdomain   |
  | WEB-001   | My Blog  | TECHNOLOGY    | DEPLOYING | my-blog-123 |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('系統中有以下網站：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.website.upsert({
      where: { id: row['websiteId'] },
      update: {},
      create: {
        id: row['websiteId'],
        name: row['siteName'],
        industry: row['industryTheme'] ?? null,
        status: row['status'],
        subdomain: row['subdomain'] ?? null,
      },
    });

    // 儲存 ID 到 World
    this.ids.set(row['websiteId'], row['websiteId']);
  }
});
```

### Pattern 2: 建立部署日誌（關聯 DataTable）

```gherkin
Given 網站 "WEB-001" 的部署日誌為：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
  | INSTALL_WORDPRESS        | completed |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('網站 {string} 的部署日誌為：', async function (this: CustomWorld, websiteId: string, table: DataTable) {
  // 建立或取得 Deployment
  let deployment = await this.prisma.deployment.findFirst({
    where: { websiteId },
  });

  if (!deployment) {
    deployment = await this.prisma.deployment.create({
      data: {
        id: `DEP-${websiteId}`,
        websiteId,
      },
    });
    this.ids.set(`deployment_${websiteId}`, deployment.id);
  }

  // 建立部署日誌
  const statusMapping: Record<string, string> = {
    completed: 'COMPLETED',
    running: 'RUNNING',
    failed: 'FAILED',
  };

  const rows = table.hashes();
  for (const row of rows) {
    await this.prisma.deploymentLog.create({
      data: {
        deploymentId: deployment.id,
        stepName: row['stepName'],
        status: statusMapping[row['status']] ?? row['status'],
      },
    });
  }
});
```

### Pattern 3: 外部服務狀態（基礎設施）

```gherkin
Given 網站 "WEB-001" 的基礎設施狀態為 "unavailable"
```

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('網站 {string} 的基礎設施狀態為 {string}', async function (this: CustomWorld, websiteId: string, state: string) {
  // 配置外部服務 Fake 的回應行為
  this.external.infrastructure.setStatus(websiteId, state);
});
```

### Pattern 4: 外部服務狀態（WordPress）

```gherkin
Given 網站 "WEB-001" 的 WordPress 狀態為 "stopped"
```

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('網站 {string} 的 WordPress 狀態為 {string}', async function (this: CustomWorld, websiteId: string, state: string) {
  this.external.wordpress.setStatus(websiteId, state);
});
```

### Pattern 5: 外部服務狀態（資料庫連線）

```gherkin
Given 網站 "WEB-001" 的資料庫狀態為 "unreachable"
```

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('網站 {string} 的資料庫狀態為 {string}', async function (this: CustomWorld, websiteId: string, state: string) {
  this.external.database.setStatus(websiteId, state);
});
```

### Pattern 6: DNS 記錄衝突

```gherkin
Given 系統中已有以下 DNS 記錄：
  | subdomain   |
  | my-blog-123 |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('系統中已有以下 DNS 記錄：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  for (const row of rows) {
    this.external.dns.addExistingRecord(row['subdomain']);
  }
});
```

---

## 外部服務 Fake 設計範例

### Port Interface + Fake Implementation

```typescript
// app/ports/infrastructure-port.ts（Port Interface）
export interface InfrastructurePort {
  checkStatus(websiteId: string): Promise<string>;
}

// ${HELPERS_DIR}/fake-infrastructure.ts（Fake Implementation）
import { InfrastructurePort } from '@/app/ports/infrastructure-port';

export class FakeInfrastructure implements InfrastructurePort {
  private statuses = new Map<string, string>(); // websiteId → status

  setStatus(websiteId: string, status: string): void {
    /** Given 步驟使用此方法配置狀態 */
    this.statuses.set(websiteId, status);
  }

  async checkStatus(websiteId: string): Promise<string> {
    return this.statuses.get(websiteId) ?? 'available';
  }
}
```

---

## World 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `this.prisma` | 取得 Prisma Client | `await this.prisma.website.create(...)` |
| `table.hashes()` | 讀取 Gherkin DataTable | `const rows = table.hashes()` |
| `this.external` | 取得外部服務 Fake 容器 | `this.external.infrastructure.setStatus(...)` |
| `this.ids` | 儲存 Aggregate ID | `this.ids.set('WEB-001', website.id)` |

---

## Critical Rules（程式碼範例）

### R2: 使用 Prisma Client

```typescript
// ✅ 正確：使用 Prisma
await this.prisma.website.create({
  data: { id: 'WEB-001', name: 'My Blog', status: 'DEPLOYING' },
});

// ❌ 錯誤：使用原始物件
const website = { id: 'WEB-001', name: 'My Blog', status: 'DEPLOYING' };
```

### R3: 使用 Repository Pattern

```typescript
// ✅ 正確：使用 Repository
const repo = this.repos.website;
await repo.save(website);

// ❌ 錯誤：在 step 中直接操作（Given 步驟可直接用 Prisma，但生產程式碼用 Repository）
```

**注意**：在 Given 步驟中，直接使用 `this.prisma` 寫入資料庫是允許的（因為這是測試前置資料設定）。Repository 主要用於 Service 的生產程式碼。

### R4: 中文狀態映射到英文 enum

```typescript
// ✅ status: 'DEPLOYING'
// ❌ status: '部署中'
```

### R5: 儲存 ID 到 this.ids

```typescript
// ✅ 正確：儲存到 this.ids
this.ids.set('WEB-001', website.id);

// ❌ 錯誤：沒有儲存
await this.prisma.website.create({ data: { ... } });
```

### R7: 使用 upsert 而非 create

Repository.save() 應使用 `prisma.model.upsert()` 以支援 upsert 語意。

### R8: 外部服務狀態使用 this.external

```typescript
// ✅ 正確：配置 Fake
this.external.infrastructure.setStatus(websiteId, 'unavailable');

// ❌ 錯誤：寫入資料庫模擬外部狀態
await this.prisma.$executeRaw`INSERT INTO infra_status ...`;
```

---

## File Organization

```
# 放置位置見 ${ARCHITECTURE_PATH}
app/
├── repositories/            # Repository 實作
│   ├── website-repository.ts
│   ├── deployment-repository.ts
│   └── deployment-log-repository.ts
└── ports/                   # Port Interfaces
    ├── infrastructure-port.ts
    ├── wordpress-port.ts
    └── dns-port.ts

${FEATURE_DIR}/
├── support/                           # cucumber-js support
│   ├── world.ts                       # CustomWorld 定義
│   └── hooks.ts                       # BeforeAll / Before / After / AfterAll
├── helpers/                           # Fake Implementations（${HELPERS_DIR}）
│   ├── fake-infrastructure.ts
│   ├── fake-wordpress.ts
│   └── fake-dns.ts
└── steps/                             # ${STEP_DEFINITIONS_DIR}
    └── aggregate-given/               # Aggregate Given Step Definitions
        ├── website.ts
        ├── deployment-log.ts
        ├── infrastructure-state.ts
        ├── wordpress-state.ts
        ├── database-state.ts
        └── dns-records.ts
```

---

**文件版本**：System-Actor E2E cucumber-js Version 1.0
**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
