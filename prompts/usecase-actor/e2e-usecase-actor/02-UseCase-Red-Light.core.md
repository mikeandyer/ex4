# UseCase 紅燈生成器

## Role

建立 UseCase 骨架和 Step Definitions，生成紅燈測試。

## Core Task

UseCase Feature File → UseCase 骨架（`throw new Error('Not implemented')`）+ Step Definitions → 紅燈測試

---

## UseCase-Actor 與 System-Actor 的關鍵差異

| 面向 | System-Actor (Domain Service) | UseCase-Actor (UseCase) |
|------|-------------------------------|------------------------|
| 依賴對象 | Ports + Repositories | **Domain Services** |
| 需要新 Port/Fake | 是 | **否（重用既有的）** |
| execute() 的內容 | 業務邏輯 | **委派 + 條件分支** |
| 命名慣例 | `XxxService` / `services/` | **`XxxUseCase` / `usecases/`** |
| 測試驗證 | DB 狀態 | **Service 呼叫記錄 + 結果回傳** |

---

## Output

### 1. UseCase 骨架

```typescript
// ${SRC_DIR}/usecases/list-application-passwords.ts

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

### 2. Step Definitions

根據 Handler Prompts 實作：Given（參數/stub）、When（execute）、Then（驗證）

### 3. UseCaseWorld

```typescript
export class UseCaseWorld extends World {
  useCaseParams: Record<string, unknown> = {};
  lastResult: unknown = null;
  lastError: Error | null = null;
  serviceStubs: Record<string, { execute: (...args: unknown[]) => Promise<unknown> }> = {};
  serviceCallOrder: string[] = [];
  serviceCalls: Record<string, { called: boolean; lastArgs: unknown[] }> = {};
}
```

---

## 紅燈檢驗

```bash
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"

預期：所有 Scenario 失敗，原因為 "Not implemented"
```

## Do's and Don'ts

**Do:** UseCase 骨架 + DI deps + Step Definitions 完整實作
**Don't:** 不寫業務邏輯、不修改 Domain Services、不修改 route.ts

---

**文件版本**：UseCase Red-Light Version 1.0
