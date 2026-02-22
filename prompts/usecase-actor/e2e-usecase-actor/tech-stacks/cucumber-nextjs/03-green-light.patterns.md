# 03 Green Light — Code Patterns (cucumber-nextjs)

> 對應核心文件：`03-Orchestrator-Green-Light.core.md`

## 單一 Service UseCase 實作

```typescript
// ${SRC_DIR}/usecases/list-application-passwords.ts

export class ListApplicationPasswordsUseCase {
  constructor(private deps: ListApplicationPasswordsDeps) {}

  async execute(params: { userId: string; requesterId: string; requesterRole: string }) {
    return this.deps.listApplicationPasswordsService.execute(params);
  }
}
```

## 多 Service UseCase 實作（依序呼叫）

```typescript
// ${SRC_DIR}/usecases/create-post.ts

export class CreatePostUseCase {
  constructor(private deps: CreatePostDeps) {}

  async execute(params: { title: string; status: string; requesterId: string; requesterRole: string }) {
    await this.deps.checkPermissionsService.execute(params);
    await this.deps.validateInputService.execute(params);
    const { slug } = await this.deps.generateSlugService.execute({ title: params.title });
    return this.deps.insertPostService.execute({ ...params, slug });
  }
}
```

## 多 Service UseCase 實作（含條件分支）

```typescript
// ${SRC_DIR}/usecases/update-user.ts

export class UpdateUserUseCase {
  constructor(private deps: UpdateUserDeps) {}

  async execute(params: { userId: string; roleChange?: string; profileData?: object }) {
    if (params.roleChange) {
      await this.deps.validateRoleChangeService.execute(params);
    } else {
      await this.deps.validateProfileUpdateService.execute(params);
    }
    return this.deps.persistUserService.execute(params);
  }
}
```

## 回應豐富化（Service 回傳 void 或部分結構）

刪除類操作的 Domain Service 通常回傳 `void`，但 Feature 契約要求 `{ deleted: true }` 或 `{ deleted: true, count: N }`。UseCase 層負責補全，不修改 Service。

**Pattern A：Service 回傳 void → UseCase 構造確認結果**

```typescript
// ${SRC_DIR}/usecases/delete-application-password.ts

import type {
  DeleteApplicationPasswordService,
  DeleteApplicationPasswordCommand,
} from '../services/application-passwords';

export interface DeleteApplicationPasswordDeps {
  deleteApplicationPasswordService: DeleteApplicationPasswordService;
}

export interface DeleteApplicationPasswordResult {
  deleted: boolean;
}

export class DeleteApplicationPasswordUseCase {
  constructor(private readonly deps: DeleteApplicationPasswordDeps) {}

  async execute(
    command: DeleteApplicationPasswordCommand,
  ): Promise<DeleteApplicationPasswordResult> {
    await this.deps.deleteApplicationPasswordService.execute(command);
    return { deleted: true };
  }
}
```

**Pattern B：Service 回傳部分結構 → UseCase 補全欄位**

```typescript
// ${SRC_DIR}/usecases/delete-all-application-passwords.ts

import type {
  DeleteAllApplicationPasswordsService,
  DeleteAllApplicationPasswordsCommand,
} from '../services/application-passwords';

export interface DeleteAllApplicationPasswordsDeps {
  deleteAllApplicationPasswordsService: DeleteAllApplicationPasswordsService;
}

export interface DeleteAllApplicationPasswordsResult {
  deleted: boolean;
  count: number;
}

export class DeleteAllApplicationPasswordsUseCase {
  constructor(private readonly deps: DeleteAllApplicationPasswordsDeps) {}

  async execute(
    command: DeleteAllApplicationPasswordsCommand,
  ): Promise<DeleteAllApplicationPasswordsResult> {
    // Service returns { count: number }; UseCase enriches to { deleted: true, count: number }
    const result = await this.deps.deleteAllApplicationPasswordsService.execute(command);
    return { deleted: true, count: result.count };
  }
}
```

**判斷規則**：對照 Feature File 的 `Then 回傳 Domain Service 的結果：{ ... }` 與 Service 介面回傳型別：

| Service 回傳 | UseCase 做法 |
|-------------|-------------|
| `void` | `await` 後自行構造回傳值 |
| 部分欄位（如 `{ count }`）| 從 result 取值並補全缺少的欄位 |
| 完整結構 | 直接 `return this.deps.service.execute(params)` |

## 測試指令

```bash
# 綠燈測試
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"
```

## 常見錯誤修正

| 錯誤訊息 | 修正 |
|---------|------|
| `Error: Not implemented` | 實作 UseCase execute() |
| `Expected spy to be called` | UseCase 沒有呼叫該 Service |
| `Expected call order [A, B] but got [B, A]` | 調整呼叫順序 |
| `Expected error to be thrown` | 移除不必要的 try-catch |
| `Expected spy not to be called` | 修正條件分支邏輯 |
