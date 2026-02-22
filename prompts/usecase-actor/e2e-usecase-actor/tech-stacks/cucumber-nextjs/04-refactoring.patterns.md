# 04 Refactoring — Code Patterns (cucumber-nextjs)

> 對應核心文件：`04-Orchestrator-Refactoring.core.md`

## 測試指令

```bash
# 重構前/後都執行
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"
```

## UseCase 常見重構

### 提取參數轉換

```typescript
// Before
async execute(params: { title: string; status: string; requesterId: string }) {
  await this.deps.checkPermissionsService.execute({
    requesterId: params.requesterId,
    action: 'create',
    resource: 'post',
  });
  // ...
}

// After
private toPermissionParams(params: { requesterId: string }) {
  return { requesterId: params.requesterId, action: 'create' as const, resource: 'post' as const };
}

async execute(params: { title: string; status: string; requesterId: string }) {
  await this.deps.checkPermissionsService.execute(this.toPermissionParams(params));
  // ...
}
```

### 整理 Step Definition imports

```typescript
// Before: 散落各處的 import
import { Given } from '@cucumber/cucumber';
import { expect } from 'chai';
import { OrchestratorWorld } from '../../support/orchestrator-world';

// After: barrel import
import { Given } from '@cucumber/cucumber';
import { expect } from 'chai';
import type { OrchestratorWorld } from '../../support/orchestrator-world';
```
