# Bridge-Command-Handler — Code Patterns (cucumber-nextjs)

> 對應核心文件：`handlers/Bridge-Command-Handler.core.md`

## Name → ID 查找

```typescript
// Background 步驟（User-Actor）已透過 API 建立資源，ID 存在 this.ids 中
// 例如：When user "Alice" creates a website with name "My Blog"
//       → POST /api/v1/websites → response 的 ID 被存入 this.ids.set("My Blog", id)

const websiteId = this.ids.get(websiteName);
if (!websiteId) {
  throw new Error(`找不到網站 '${websiteName}' 的 ID，請確認 Background 步驟正確執行`);
}
```

## Try/Catch 執行模式

```typescript
try {
  const result = await service.execute(websiteId, options);
  this.lastResult = result;
  this.lastError = null;
} catch (e) {
  if (e instanceof Error && e.message === 'Not yet implemented') {
    throw new Error('Not yet implemented');
  }
  this.lastError = e as Error;
  this.lastResult = null;
}
```

## 不在 When 中驗證

```typescript
// 正確：不驗證，只儲存
this.lastResult = result;

// 錯誤：在 When 中驗證
expect(result).to.not.be.null;
```

---

## Pattern 1: 執行部署流程（多參數）

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統對已建立的網站 {string} 執行部署流程，CPU {int} 核、記憶體 {string}、儲存 {string}，類型 {string}', async function (this: CustomWorld, websiteName: string, cpu: number, memory: string, storage: string, infraType: string) {
  /**[事件風暴部位: Orchestrator Command - DeploymentPipeline]*/

  // Bridge: Name → ID 查找
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // 從 this.services 取得 Orchestrator Service
  const service = this.services.deploymentPipeline;

  try {
    const result = await service.execute(websiteId, {
      cpu,
      memory,
      storage,
      infrastructureType: infraType,
    });
    this.lastResult = result;
    this.lastError = null;
  } catch (e) {
    if (e instanceof Error && e.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = e as Error;
    this.lastResult = null;
  }
});
```

## Pattern 2: 執行簡單編排（單參數）

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統對已建立的網站 {string} 執行備份流程', async function (this: CustomWorld, websiteName: string) {
  /**[事件風暴部位: Orchestrator Command - BackupPipeline]*/

  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  const service = this.services.backupPipeline;

  try {
    const result = await service.execute(websiteId);
    this.lastResult = result;
    this.lastError = null;
  } catch (e) {
    if (e instanceof Error && e.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = e as Error;
    this.lastResult = null;
  }
});
```

## Pattern 3: 需要從 DB 查詢相關屬性

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統對已建立的網站 {string} 執行完整部署流程', async function (this: CustomWorld, websiteName: string) {
  /**[事件風暴部位: Orchestrator Command - FullDeployment]*/

  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // （可選）從 DB 查詢相關屬性
  const website = await this.repos.website.findById(websiteId);
  const subdomain = website?.subdomain ?? null;

  const service = this.services.fullDeployment;

  try {
    const result = await service.execute(websiteId, { subdomain });
    this.lastResult = result;
    this.lastError = null;
  } catch (e) {
    if (e instanceof Error && e.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = e as Error;
    this.lastResult = null;
  }
});
```

---

## Critical Rules 程式碼範例

### R1: 必須從 this.ids 查找 ID

```typescript
// 正確：從 this.ids 查找
const websiteId = this.ids.get(websiteName);

// 錯誤：硬編碼 ID
const websiteId = 'WEB-001';
```

### R2: 找不到 ID 時 throw Error

```typescript
// 正確：明確報錯
if (!websiteId) {
  throw new Error(`找不到網站 '${websiteName}' 的 ID`);
}

// 錯誤：忽略（會導致後續操作失敗，錯誤訊息不明確）
await service.execute(undefined as any, options);
```

### R3: Not yet implemented 必須重新拋出

```typescript
// 正確
if (e instanceof Error && e.message === 'Not yet implemented') {
  throw new Error('Not yet implemented');
}

// 錯誤
throw e; // cucumber-js 顯示 Error 而非 Failed
```

### R4: 從 this.services 取得 Orchestrator Service

```typescript
// 正確
const service = this.services.deploymentPipeline;

// 錯誤
const service = new DeploymentPipeline(...);
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator-commands/           # Orchestrator Bridge Commands
    ├── index.ts
    ├── deployment-pipeline.ts       # 執行部署流程
    └── {other-pipeline}.ts          # 其他編排流程
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
