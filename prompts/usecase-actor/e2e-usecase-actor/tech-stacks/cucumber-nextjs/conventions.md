# Conventions (cucumber-nextjs) — Orchestrator UseCase

## File Naming
- 所有 TypeScript 檔案使用 **kebab-case** 命名，副檔名 `.ts`
- UseCase：`list-application-passwords.ts`、`create-post.ts`
- Step Definitions：`api-params.ts`、`execute-usecase.ts`、`delegation.ts`
- Prisma Schema：`prisma/schema.prisma`

## Module System
- 使用 ES Module（`import` / `export`）
- 每個目錄的 `index.ts` 作為 barrel file，匯出公開介面

## UseCase Pattern

### DI（Dependency Injection）
- UseCase constructor 接收 `deps` 物件
- `deps` 介面定義所有需要的 Domain Services
- 測試時注入 spy/stub，正式環境注入真實 Service

```typescript
export interface XxxDeps {
  fooService: FooService;
  barService: BarService;
}

export class XxxUseCase {
  constructor(private deps: XxxDeps) {}

  async execute(params: Params): Promise<Result> {
    // ...
  }
}
```

### 命名規則（參照 architecture.md 命名對照規則）
- 檔名：`kebab-case`（e.g., `list-application-passwords.ts`）
- Class：`PascalCase` + `UseCase` 後綴（e.g., `ListApplicationPasswordsUseCase`）
- Deps 介面：`PascalCase` + `Deps` 後綴（e.g., `ListApplicationPasswordsDeps`）

## Context Object (OrchestratorWorld)

```typescript
this.useCaseParams    // Given 設定的 UseCase 參數
this.lastResult       // UseCase 執行成功的結果
this.lastError        // UseCase 執行失敗的錯誤
this.serviceStubs     // Service stub 覆寫
this.serviceCallOrder // Service 呼叫順序記錄
this.serviceCalls     // 個別 Service 呼叫記錄（called, lastArgs）
```

## Step Definition 語法

```typescript
import { Given, When, Then } from '@cucumber/cucumber';

Given('API 層提供：{string}', async function (this: OrchestratorWorld, params: string) {
  // ...
});

When('UseCase 執行 {string}', async function (this: OrchestratorWorld, name: string) {
  // ...
});

Then('委派至 {string}，傳入相同參數', async function (this: OrchestratorWorld, service: string) {
  // ...
});
```

## 測試指令

```bash
# 執行 Orchestrator 測試
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"
```
