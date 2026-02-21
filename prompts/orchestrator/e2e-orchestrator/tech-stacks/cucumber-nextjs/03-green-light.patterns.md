# 03 Green Light — Code Patterns (cucumber-nextjs)

> 對應核心文件：`03-Orchestrator-Green-Light.core.md`

## 測試執行策略

```bash
# Stage 1 開發：先跑隔離測試（快速迭代）
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"

# Stage 2 開發：跑整合測試
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"

# 完成階段：執行全部（總回歸測試）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## 紅燈確認指令

```bash
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature
```

---

## Stage 1: Pipeline Implementation

### 方式 A：同步編排（async/await try/catch）

```typescript
export class DeploymentPipeline {
  async execute(websiteId: string, options: DeploymentOptions): Promise<void> {
    let currentStep: string | null = null;
    try {
      await this.startDeployment.execute(websiteId);

      currentStep = 'PROVISION_INFRASTRUCTURE';
      await this.provisionInfrastructure.execute(websiteId, options.cpu, options.memory, options.storage, options.infrastructureType);

      currentStep = 'INSTALL_WORDPRESS';
      await this.installWordpress.execute(websiteId);

      currentStep = 'CONFIGURE_WORDPRESS';
      await this.configureWordpress.execute(websiteId);

      currentStep = 'CONFIGURE_DNS';
      await this.configureDns.execute(websiteId);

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

### 方式 B：Task Queue（BullMQ）

```typescript
// 範例概念 — 依 Feature File 描述調整
import { Queue, Worker } from 'bullmq';

const deploymentQueue = new Queue('deployment');

export async function enqueueDeployment(websiteId: string, options: DeploymentOptions) {
  await deploymentQueue.add('deploy', { websiteId, ...options });
}
```

### 方式 C：Workflow Engine（Temporal）

```typescript
// 範例概念 — 依 Feature File 描述調整
import { proxyActivities, defineWorkflow } from '@temporalio/workflow';

const { startDeployment, provisionInfrastructure } = proxyActivities<Activities>();

export async function deploymentWorkflow(websiteId: string, options: DeploymentOptions) {
  await startDeployment(websiteId);
  await provisionInfrastructure(websiteId, options);
  // ...
}
```

### Stage 1 完成條件

```bash
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"
# 6 scenarios passed, 0 failed
```

---

## Stage 2: API Wiring

### 修改 Next.js API Route Handler

```typescript
// app/api/v1/websites/route.ts — 修改 POST handler（概念）
export async function POST(request: NextRequest) {
  const body = await request.json();

  const saved = await service.execute({
    userId,
    name: body.name,
    description: body.description,
    industry: body.industry,
  });

  // ↓ 新增：如果有部署參數，自動觸發部署
  if (body.cpu !== undefined) {
    const deploymentPipeline = buildDeploymentPipeline(prisma);
    await deploymentPipeline.execute(saved.id, {
      cpu: Number(body.cpu),
      memory: body.memory,
      storage: body.storage,
      infrastructureType: body.infrastructureType,
    });
  }

  return NextResponse.json({ ... }, { status: 201 });
}
```

### Gherkin 整合測試的部署參數

```gherkin
When user "Alice" creates a website with the following details:
  | name               | My Blog    |
  | industry           | TECHNOLOGY |
  | cpu                | 2          |
  | memory             | 4GB        |
  | storage            | 20GB       |
  | infrastructureType | kubernetes |
```

### Stage 2 完成條件

```bash
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"
# 1 scenario passed, 0 failed
```

---

## 完成驗證指令

```bash
# Stage 1
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"

# Stage 2
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "整合流程"

# 最終驗證（必須）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

**只有當 `npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"` 顯示所有測試 PASSED 時，才算完成綠燈階段。**

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
