# UseCase Then — Code Patterns (cucumber-nextjs)

> 對應核心 Handler：`handlers/UseCase-Then-Handler.core.md`

## Pattern A：委派驗證

```typescript
// ${STEP_DEFINITIONS_DIR}/usecase-actor/usecase-then/delegation.ts

import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('委派至 {word}，傳入相同參數', async function (this: CustomWorld, serviceClass: string) {
  const spy = this.serviceSpy(serviceClass);
  assert.ok(spy.called, `${serviceClass} should have been called`);
  const actual = spy.lastArgs[0] as Record<string, unknown>;
  for (const [key, value] of Object.entries(this.useCaseParams)) {
    assert.equal(actual[key], value, `Param ${key} mismatch`);
  }
});

// 含附加說明的委派驗證（如「含 context」「含 app_id」）
// extraParam 在 Feature File 中可能是 snake_case（如 "app_id"）；
// 轉換為 camelCase 以對應 this.useCaseParams 中已轉換的 key。
Then('委派至 {word}，傳入相同參數（含 {word}）', async function (this: CustomWorld, serviceClass: string, extraParam: string) {
  const spy = this.serviceSpy(serviceClass);
  assert.ok(spy.called, `${serviceClass} should have been called`);
  const actual = spy.lastArgs[0] as Record<string, unknown>;
  for (const [key, value] of Object.entries(this.useCaseParams)) {
    assert.equal(actual[key], value, `Param ${key} mismatch`);
  }
  const camelExtra = extraParam.replace(/_([a-z])/g, (_, c: string) => c.toUpperCase());
  assert.ok(camelExtra in actual, `Expected param ${camelExtra} to be present`);
});
```

## Pattern B：結果回傳驗證

```typescript
// ${STEP_DEFINITIONS_DIR}/usecase-actor/usecase-then/result.ts

import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('回傳 Domain Service 的結果', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
});

Then('回傳 Domain Service 的結果（不含 password 明文）', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.ok(!('password' in result), 'Result should not contain password field');
});

Then('回傳 Domain Service 的結果（含 password 明文，僅此次）', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.ok('password' in result, 'Result should contain password field');
});

// 刪除操作：Domain Service 回傳 void，UseCase 補全結構（見 03-green-light.patterns.md 回應豐富化）
Then('回傳 Domain Service 的結果：\\{ deleted: true }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
});

Then('回傳 Domain Service 的結果：\\{ deleted: true, count: N }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
  assert.equal(typeof result.count, 'number');
  assert.ok((result.count as number) > 0, 'count should be > 0');
});

Then('回傳 Domain Service 的結果：\\{ deleted: true, count: 0 }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
  assert.equal(result.count, 0);
});
```

> **注意**：`{ deleted: true }` 系列步驟對應的是**回應豐富化**模式。Domain Service 本身回傳 `void` 或 `{ count }` — `deleted: true` 由 UseCase 加入。若 `lastResult` 為 `null` 或 `result.deleted` 為 `undefined`，問題在 UseCase 的 `execute()` 而非 Step Definition。

## Pattern C：依序呼叫驗證

```typescript
Then('依序呼叫：{string}', async function (this: CustomWorld, chain: string) {
  const expected = chain.split(' → ').map((s) => s.trim());
  assert.deepEqual(this.serviceCallOrder, expected);
});
```

## Pattern D：錯誤傳遞驗證

```typescript
// ${STEP_DEFINITIONS_DIR}/usecase-actor/usecase-then/error.ts

Then('錯誤向上傳遞', async function (this: CustomWorld) {
  assert.notEqual(this.lastError, null, 'Expected an error to be propagated');
  assert.ok(this.lastError instanceof Error, 'Expected error to be an Error instance');
  assert.equal(this.lastResult, null, 'Expected no result when error propagated');
  // 確保錯誤來自 Domain Service，不是 UseCase 骨架的 "Not implemented"
  assert.ok(
    !this.lastError!.message.includes('Not implemented'),
    `Expected Domain Service error, got UseCase skeleton error: "${this.lastError!.message}"`,
  );
});
```

## Pattern E：Service 未呼叫驗證

```typescript
Then('{word} 未被呼叫', async function (this: CustomWorld, serviceClass: string) {
  const spy = this.serviceSpy(serviceClass);
  assert.equal(spy.called, false, `${serviceClass} should not have been called`);
});
```
