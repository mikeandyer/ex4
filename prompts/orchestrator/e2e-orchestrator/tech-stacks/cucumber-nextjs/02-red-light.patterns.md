# 02 Red Light — Code Patterns (cucumber-nextjs)

> 對應核心文件：`02-Orchestrator-Red-Light.core.md`

## Orchestrator Service 骨架

```typescript
// ${SERVICES_DIR}/deployment-pipeline.ts

export interface DeploymentOptions {
  cpu: number;
  memory: string;
  storage: string;
  infrastructureType: string;
}

export class DeploymentPipeline {
  /**部署流程編排器 — 串接所有部署相關 Domain Services。*/

  constructor(
    private readonly startDeployment: StartDeploymentService,
    private readonly provisionInfrastructure: ProvisionInfrastructureService,
    private readonly installWordpress: InstallWordPressService,
    private readonly configureWordpress: ConfigureWordPressService,
    private readonly configureDns: ConfigureDNSService,
    private readonly handleDeploymentFailure: HandleDeploymentFailureService,
  ) {}

  async execute(websiteId: string, options: DeploymentOptions): Promise<void> {
    /**執行完整部署流程*/
    throw new Error('Not yet implemented'); // 紅燈：尚未實作
  }
}
```

## Bridge Command Steps

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator-commands/deployment-pipeline.ts
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統對已建立的網站 {string} 執行部署流程，CPU {int} 核、記憶體 {string}、儲存 {string}，類型 {string}', async function (this: CustomWorld, websiteName: string, cpu: number, memory: string, storage: string, infraType: string) {
  /**[事件風暴部位: Orchestrator Command - DeploymentPipeline]*/

  // Bridge: Name → ID 查找
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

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

## Bridge Given Steps（失敗條件設定）

```typescript
// Bridge = Name→ID 查找 + 既有 System-Actor Step 的 Fake 呼叫
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('已建立的網站 {string} 的基礎設施狀態為 {string}', async function (this: CustomWorld, websiteName: string, status: string) {
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }
  // ↓ 查看既有的 aggregate-given/infrastructure-status.ts 怎麼呼叫，複製過來
  await this.external.infrastructure.setStatus(websiteId, status);
});
```

```typescript
Given('已建立的網站 {string} 的資料庫狀態為 {string}', async function (this: CustomWorld, websiteName: string, status: string) {
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }
  // ↓ 查看既有的 aggregate-given/database-status.ts 怎麼呼叫，複製過來
  const website = await this.repos.website.findById(websiteId);
  if (website) {
    await this.external.wordpress.setDbStatus(website.subdomain, status);
  }
});
```

```typescript
Given('已建立的網站 {string} 的子網域已有 DNS 記錄', async function (this: CustomWorld, websiteName: string) {
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }
  // ↓ 查看既有的 aggregate-given/dns-record-given.ts 怎麼呼叫，複製過來
  const website = await this.repos.website.findById(websiteId);
  if (website) {
    await this.external.dns.addExistingRecord(website.subdomain);
  }
});
```

## Setup Given Step（管線隔離用）

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator-given/setup-website.ts
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('使用者 {string} 已建立網站，名稱 {string}，產業 {string}', async function (this: CustomWorld, userName: string, name: string, industry: string) {
  /**[事件風暴部位: Setup Given - Direct Website Creation]
   * 直接透過 WebsiteService 建立網站，不透過 API，不觸發自動部署。
   */

  // 取得使用者 ID
  const userId = this.ids.get(userName);
  if (!userId) {
    throw new Error(`找不到使用者 '${userName}' 的 ID`);
  }

  // 直接呼叫 WebsiteService（不透過 API，不觸發自動部署）
  const service = this.services.websiteService;
  const website = await service.execute({
    userId,
    name,
    industry,
  });

  // 儲存動態 ID，供後續 Bridge Steps 使用
  this.ids.set(name, website.id);
});
```

## Bridge Query Steps

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator-query/query-deployment-logs.ts
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('查詢已建立的網站 {string} 的部署日誌', async function (this: CustomWorld, websiteName: string) {
  /**[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]*/
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  const userId = this.ids.get('current_user') ?? 'USER-DEFAULT';
  const token = this.jwtHelper.generateToken({ userId });
  const response = await this.apiClient.get(
    `/api/v1/websites/${websiteId}/logs?type=deployment`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  this.lastResponse = response;
});
```

## 更新 World 物件接線

```typescript
// ${ALL_FEATURES_DIR}/support/world.ts 或 hooks.ts
import { DeploymentPipeline } from '@/app/services/deployment-pipeline';

this.services.deploymentPipeline = new DeploymentPipeline(
  this.services.startDeployment,
  this.services.provisionInfrastructure,
  this.services.installWordpress,
  this.services.configureWordpress,
  this.services.configureDns,
  this.services.handleDeploymentFailure,
);
```

## 更新 barrel files（index.ts）

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator-commands/index.ts
export * from './deployment-pipeline';

// ${STEP_DEFINITIONS_DIR}/orchestrator-given/index.ts
export * from './setup-website';
export * from './infrastructure-status';
export * from './database-status';
export * from './dns-record-conflict';

// ${STEP_DEFINITIONS_DIR}/orchestrator-query/index.ts
export * from './query-deployment-logs';
```

## 盤點既有步驟範例

| 步驟 | 是否已存在 | 來源 |
|------|-----------|------|
| `user "Alice" authenticates successfully` | 已存在 | User-Actor |
| `user "Alice" creates a website...` | 已存在 | User-Actor（整合測試用） |
| `the operation succeeds` | 已存在 | User-Actor |
| `操作成功` / `操作失敗` | 已存在 | System-Actor |
| `user "Alice" queries website "My Blog"` | 已存在 | User-Actor |
| `回應中應包含：` | 已存在 | System-Actor |
| `日誌應包含：` | 已存在 | System-Actor |
| `使用者 "..." 已建立網站，名稱 "..."，產業 "..."` | **需新增** | Setup Given |
| `系統對已建立的網站 "..." 執行部署流程，...` | **需新增** | Bridge-Command-Handler |
| `查詢已建立的網站 "..." 的部署日誌` | **需新增** | Bridge-Query-Handler |
| `已建立的網站 "..." 的基礎設施狀態為 "..."` | **需新增** | Bridge-Given-Handler |

## 預期紅燈測試結果

```bash
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature

# 預期輸出：
# Failing scenarios:
#   整合測試：狀態不符（PROVISIONING ≠ ACTIVE，因為 API 尚未串接部署）
#   隔離測試：Error: Not yet implemented（DeploymentPipeline 尚未實作）
#
# 0 scenarios passed, 7 failed, 0 error
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
