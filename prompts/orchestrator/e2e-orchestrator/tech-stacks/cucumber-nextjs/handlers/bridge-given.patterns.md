# Bridge-Given-Handler — Code Patterns (cucumber-nextjs)

> 對應核心文件：`handlers/Bridge-Given-Handler.core.md`

## Pattern A: Bridge Given 通用模板

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 的{某狀態}為 {string}', async function (this: CustomWorld, websiteName: string, status: string) {
  /**[事件風暴部位: Bridge Given - {State Description}]*/

  // 第一步：Bridge — Name → ID 查找
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // 第二步（可選）：如果 Fake 方法需要 subdomain 等衍生屬性，從 DB 查詢
  // const website = await this.repos.website.findById(websiteId);
  // const subdomain = website.subdomain;

  // 第三步：呼叫 Fake 方法（與既有 System-Actor Step 相同）
  // → 查看 ${STEP_DEFINITIONS_DIR}/aggregate-given/ 中同功能的 Step，
  //   複製它的 this.external.xxx 呼叫
  // ...
});
```

## Pattern A 範例：如何從既有 Step 推導

假設既有的 System-Actor Step 是：

```typescript
// ${STEP_DEFINITIONS_DIR}/aggregate-given/database-status.ts（既有）
Given('網站 {string} 的資料庫狀態為 {string}', async function (this: CustomWorld, websiteId: string, status: string) {
  const website = await this.repos.website.findById(websiteId);
  if (website) {
    await this.external.wordpress.setDbStatus(website.subdomain, status);
  }
});
```

那麼 Bridge 版本就是：

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator-given/database-status.ts（新增）
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 的資料庫狀態為 {string}', async function (this: CustomWorld, websiteName: string, status: string) {
  /**[事件風暴部位: Bridge Given - Database State]*/

  // Bridge: Name → ID
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // 以下邏輯與既有 System-Actor Step 相同
  const website = await this.repos.website.findById(websiteId);
  if (website) {
    await this.external.wordpress.setDbStatus(website.subdomain, status);
  }
});
```

---

## Pattern B: Prerequisite Given 範例

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 已完成部署前置步驟至 {string}', async function (this: CustomWorld, websiteName: string, targetStep: string) {
  /**[事件風暴部位: Prerequisite Given - Advance Deployment State]*/

  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // 步驟推進映射（按部署流程順序）
  const stepSequence = [
    'START_DEPLOYMENT',
    'PROVISION_INFRASTRUCTURE',
    'INSTALL_WORDPRESS',
    'CONFIGURE_WORDPRESS',
    'CONFIGURE_DNS',
  ];

  const targetIndex = stepSequence.indexOf(targetStep);
  if (targetIndex === -1) {
    throw new Error(`未知的部署步驟：${targetStep}`);
  }

  // 步驟 → Service 映射
  const stepServices: Record<string, { execute: (websiteId: string) => Promise<void> }> = {
    'START_DEPLOYMENT': this.services.startDeployment,
    'PROVISION_INFRASTRUCTURE': this.services.provisionInfrastructure,
    'INSTALL_WORDPRESS': this.services.installWordpress,
    'CONFIGURE_WORDPRESS': this.services.configureWordpress,
    'CONFIGURE_DNS': this.services.configureDns,
  };

  // 依序呼叫 Services 直到目標步驟（含）
  for (let i = 0; i <= targetIndex; i++) {
    const stepName = stepSequence[i];
    const service = stepServices[stepName];
    await service.execute(websiteId);
  }
});
```

---

## Pattern C: Global State Given 範例

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('共享 MySQL 狀態為 {string}', async function (this: CustomWorld, status: string) {
  /**[事件風暴部位: Global State Given - MySQL Availability]*/
  await this.external.mysql.setAvailable(status !== 'unavailable');
});
```

```typescript
Given('Docker Engine 狀態為 {string}', async function (this: CustomWorld, status: string) {
  await this.external.docker.setAvailable(status !== 'unavailable');
});
```

```typescript
Given('Cloudflare API 狀態為 {string}', async function (this: CustomWorld, status: string) {
  await this.external.dns.setApiStatus(status);
});
```

---

## Critical Rules 程式碼範例

### R1: 必須從 this.ids 查找 ID（Pattern A、B）

```typescript
// 正確
const websiteId = this.ids.get(websiteName);

// 錯誤
const websiteId = 'WEB-001';
```

### R2: 找不到 ID 時 throw Error

```typescript
if (!websiteId) {
  throw new Error(`找不到網站 '${websiteName}' 的 ID`);
}
```

### R3: 參考既有 Fake 實作（Pattern A、C）

```typescript
// 正確：查看既有 Step 怎麼呼叫，然後複製
await this.external.wordpress.setDbStatus(website.subdomain, status);

// 錯誤：猜測 Fake API
await this.external.database.setStatus(websiteId, status); // 可能不存在
```

### R4: 需要 DB 查詢時使用 Repository（Pattern A）

```typescript
// 正確：使用 Repository
const website = await this.repos.website.findById(websiteId);

// 錯誤：直接用 Prisma Client
const website = await this.prisma.website.findUnique({ where: { id: websiteId } });
```

### R5: Prerequisite Given 使用 this.services（Pattern B）

```typescript
// Pattern B：合理（推進部署狀態）
await this.services.startDeployment.execute(websiteId);

// Pattern A、C：不應在 Given 中呼叫 Service
// await this.services.provisionInfrastructure.execute(websiteId); // 錯誤
```

### R6: Prerequisite Given 不儲存結果（Pattern B）

```typescript
// 正確：直接呼叫，不存結果
await service.execute(websiteId);

// 錯誤：像 Bridge-Command 一樣存結果
// this.lastResult = await service.execute(websiteId); // 錯誤
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator-given/
    ├── index.ts
    ├── setup-website.ts                  # Setup Given（在 01-Step-Templates 定義）
    ├── prerequisite-deployment-step.ts   # Pattern B: 推進部署階段
    ├── infrastructure-status.ts          # Pattern A: 基礎設施狀態設定
    ├── database-status.ts                # Pattern A: 資料庫連線狀態設定
    ├── dns-record-conflict.ts            # Pattern A: DNS 記錄衝突設定
    ├── mysql-global-status.ts            # Pattern C: MySQL 全域狀態
    ├── docker-global-status.ts           # Pattern C: Docker 全域狀態
    ├── cloudflare-api-status.ts          # Pattern C: Cloudflare API 狀態
    └── nginx-global-status.ts            # Pattern C: Nginx 全域狀態
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
