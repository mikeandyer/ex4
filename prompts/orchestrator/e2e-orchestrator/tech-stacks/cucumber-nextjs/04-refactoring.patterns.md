# 04 Refactoring — Code Patterns (cucumber-nextjs)

> 對應核心文件：`04-Orchestrator-Refactoring.core.md`

## 測試指令

```bash
# 重構前後都執行，確認綠燈
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## 常見 TypeScript 重構範例

### 提取 Bridge ID 查找 helper

```typescript
// ${HELPERS_DIR}/bridge-helper.ts（重構後）

export function resolveId(ids: Map<string, string>, resourceName: string): string {
  /**從 ids Map 查找動態 ID，找不到時 throw Error。*/
  const resourceId = ids.get(resourceName);
  if (!resourceId) {
    throw new Error(`找不到資源 '${resourceName}' 的 ID，請確認 Background 步驟正確執行`);
  }
  return resourceId;
}
```

```typescript
// 重構前
When('系統對已建立的網站 {string} 執行部署流程...', async function (this: CustomWorld, websiteName: string, ...) {
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }
  // ...
});

// 重構後
import { resolveId } from '../../helpers/bridge-helper';

When('系統對已建立的網站 {string} 執行部署流程...', async function (this: CustomWorld, websiteName: string, ...) {
  const websiteId = resolveId(this.ids, websiteName);
  // ...
});
```

### 改善 Pipeline 的 step 追蹤

```typescript
// 重構前
export class DeploymentPipeline {
  async execute(websiteId: string, options: DeploymentOptions): Promise<void> {
    let currentStep: string | null = null;
    try {
      await this.startDeployment.execute(websiteId);
      currentStep = 'PROVISION_INFRASTRUCTURE';
      await this.provisionInfrastructure.execute(websiteId, ...);
      // ...
    } catch (e) { ... }
  }
}

// 重構後（使用步驟列表）
type PipelineStep = {
  name: string;
  serviceKey: keyof DeploymentPipeline;
};

export class DeploymentPipeline {
  private static readonly STEPS: PipelineStep[] = [
    { name: 'START_DEPLOYMENT', serviceKey: 'startDeployment' },
    { name: 'PROVISION_INFRASTRUCTURE', serviceKey: 'provisionInfrastructure' },
    // ...
  ];

  async execute(websiteId: string, options: DeploymentOptions): Promise<void> {
    let currentStep: string | null = null;
    try {
      for (const step of DeploymentPipeline.STEPS) {
        currentStep = step.name;
        const service = this[step.serviceKey] as { execute: (...args: any[]) => Promise<void> };
        await service.execute(websiteId, ...);
      }
    } catch (e) {
      if (currentStep) {
        await this.handleDeploymentFailure.execute({
          websiteId,
          failedStep: currentStep,
          errorMessage: e instanceof Error ? e.message : String(e),
        });
      }
    }
  }
}
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
