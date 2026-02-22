# 01 Step Templates — Code Patterns (cucumber-nextjs)

> 對應核心文件：`01-Orchestrator-Step-Templates.core.md`

## 掃描現有 Step Definitions

```bash
# 列出所有現有的 Orchestrator Step Definition 檔案
find ${STEP_DEFINITIONS_DIR}/orchestrator -type f -name "*.ts" 2>/dev/null
```

## Step Definition 樣板語法

### UseCase-Given：參數設定

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator/usecase-given/api-params.ts

import { Given } from '@cucumber/cucumber';
import { OrchestratorWorld } from '../../support/orchestrator-world';

// TODO: 實作 UseCase-Given Pattern A（參數設定）
// Handler: handlers/UseCase-Given-Handler.core.md
Given('API 層提供：{string}', async function (this: OrchestratorWorld, paramsString: string) {
  // TODO: 解析參數字串為結構化物件，儲存至 this.useCaseParams
  throw new Error('Not implemented');
});
```

### UseCase-Given：Service 錯誤模擬

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator/usecase-given/service-stubs.ts

import { Given } from '@cucumber/cucumber';
import { OrchestratorWorld } from '../../support/orchestrator-world';

// TODO: 實作 UseCase-Given Pattern B（Service 錯誤模擬）
// Handler: handlers/UseCase-Given-Handler.core.md
Given('{string} 因任意原因回傳錯誤', async function (this: OrchestratorWorld, serviceClass: string) {
  // TODO: 建立 stub，呼叫時拋出錯誤
  throw new Error('Not implemented');
});
```

### UseCase-Command：執行 UseCase

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator/usecase-commands/execute-usecase.ts

import { When } from '@cucumber/cucumber';
import { OrchestratorWorld } from '../../support/orchestrator-world';

// TODO: 實作 UseCase-Command（執行 UseCase）
// Handler: handlers/UseCase-Command-Handler.core.md
When('UseCase 執行 {string}', async function (this: OrchestratorWorld, usecaseName: string) {
  // TODO: 建構 UseCase → 注入 Services → execute(params) → 儲存結果
  throw new Error('Not implemented');
});
```

### UseCase-Then：委派驗證

```typescript
// ${STEP_DEFINITIONS_DIR}/orchestrator/usecase-then/delegation.ts

import { Then } from '@cucumber/cucumber';
import { OrchestratorWorld } from '../../support/orchestrator-world';

// TODO: 實作 UseCase-Then Pattern A（委派驗證）
// Handler: handlers/UseCase-Then-Handler.core.md
Then('委派至 {string}，傳入相同參數', async function (this: OrchestratorWorld, serviceClass: string) {
  // TODO: 驗證 Service spy 被呼叫且參數正確
  throw new Error('Not implemented');
});
```

## 輸出目錄結構

```
${STEP_DEFINITIONS_DIR}/orchestrator/
├── usecase-given/
│   ├── api-params.ts
│   └── service-stubs.ts
├── usecase-commands/
│   └── execute-usecase.ts
└── usecase-then/
    ├── delegation.ts
    ├── result.ts
    ├── call-order.ts
    └── error.ts
```
