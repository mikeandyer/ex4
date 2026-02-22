# 02 Red Light — Code Patterns (cucumber-nextjs)

> 對應核心文件：`02-Orchestrator-Red-Light.core.md`

## UseCase 骨架

### 單一 Service UseCase

```typescript
// ${SRC_DIR}/usecases/list-application-passwords.ts

import { ListApplicationPasswordsService } from '../services/list-application-passwords';

export interface ListApplicationPasswordsDeps {
  listApplicationPasswordsService: ListApplicationPasswordsService;
}

export class ListApplicationPasswordsUseCase {
  constructor(private deps: ListApplicationPasswordsDeps) {}

  async execute(params: { userId: string; requesterId: string; requesterRole: string }) {
    throw new Error('Not implemented');
  }
}
```

### 多 Service UseCase

```typescript
// ${SRC_DIR}/usecases/create-post.ts

import { CheckPermissionsService } from '../services/check-permissions';
import { ValidateInputService } from '../services/validate-input';
import { GenerateSlugService } from '../services/generate-slug';
import { InsertPostService } from '../services/insert-post';

export interface CreatePostDeps {
  checkPermissionsService: CheckPermissionsService;
  validateInputService: ValidateInputService;
  generateSlugService: GenerateSlugService;
  insertPostService: InsertPostService;
}

export class CreatePostUseCase {
  constructor(private deps: CreatePostDeps) {}

  async execute(params: { title: string; status: string; requesterId: string; requesterRole: string }) {
    throw new Error('Not implemented');
  }
}
```

## OrchestratorWorld 擴展

```typescript
// ${SUPPORT_DIR}/orchestrator-world.ts

import { World } from '@cucumber/cucumber';

export class OrchestratorWorld extends World {
  // UseCase 測試狀態
  useCaseParams: Record<string, unknown> = {};
  lastResult: unknown = null;
  lastError: Error | null = null;

  // Service spy/stub
  serviceStubs: Record<string, { execute: (...args: unknown[]) => Promise<unknown> }> = {};
  serviceCallOrder: string[] = [];
  serviceCalls: Record<string, { called: boolean; lastArgs: unknown[] }> = {};

  // Service spy 查詢
  serviceSpy(serviceClass: string) {
    return this.serviceCalls[serviceClass] ?? { called: false, lastArgs: [] };
  }

  // 解析 Services（優先 stub，fallback 真實）
  resolveServices(usecaseName: string): Record<string, unknown> {
    // 由 02-red-light 實作具體邏輯
    throw new Error('Not implemented');
  }
}
```

## 測試指令

```bash
# 執行紅燈測試（預期全部失敗）
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"

# 預期輸出：所有 Scenario 失敗，原因為 "Not implemented"
```

## 紅燈檢驗標準

- 所有 Scenario 失敗 ✅
- 失敗原因為 `Error: Not implemented` ✅
- 若有 Scenario 通過 → UseCase 骨架有誤 ❌
- 若有 Scenario 因其他原因失敗 → Step Definition 有誤 ❌
