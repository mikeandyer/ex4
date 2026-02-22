# UseCase Command — Code Patterns (cucumber-nextjs)

> 對應核心 Handler：`handlers/UseCase-Command-Handler.core.md`

## 執行 UseCase

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator/usecase-commands/execute-usecase.ts

import { When } from '@cucumber/cucumber';
import type { OrchestratorWorld } from '../../support/orchestrator-world';

When('UseCase 執行 {string}', async function (this: OrchestratorWorld, usecaseName: string) {
  // 1. 動態載入 UseCase class
  const UseCaseClass = await resolveUseCase(usecaseName);

  // 2. 建構 deps：優先用 stubs，fallback 到 spy-wrapped 真實 Service
  const deps = this.resolveServices(usecaseName);

  // 3. 建構 UseCase 實例
  const useCase = new UseCaseClass(deps);

  // 4. 執行並儲存結果
  try {
    this.lastResult = await useCase.execute(this.useCaseParams);
    this.lastError = null;
  } catch (error) {
    this.lastResult = null;
    this.lastError = error as Error;
  }
});

// UseCase 名稱到 Class 的解析
async function resolveUseCase(kebabName: string) {
  // list-application-passwords → ../usecases/list-application-passwords
  const module = await import(`${process.cwd()}/src/usecases/${kebabName}`);
  // 取得唯一的 export（XxxUseCase）
  const className = Object.keys(module).find(k => k.endsWith('UseCase'));
  if (!className) throw new Error(`UseCase not found: ${kebabName}`);
  return module[className];
}
```
