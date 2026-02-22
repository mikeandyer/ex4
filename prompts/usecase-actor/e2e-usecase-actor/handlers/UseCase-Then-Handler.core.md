# UseCase Then Handler

## 觸發條件

當 UseCase Feature File 中出現 `Then` / `And` 語句。

---

## Pattern A：委派驗證

**觸發**：`Then 委派至 <ServiceClassName>，傳入相同參數`

```typescript
Then('委派至 {word}，傳入相同參數', async function (this: UseCaseWorld, serviceClass: string) {
  const spy = this.serviceSpy(serviceClass);
  assert.ok(spy.called, `${serviceClass} should have been called`);
  const actual = spy.lastArgs[0] as Record<string, unknown>;
  for (const [key, value] of Object.entries(this.useCaseParams)) {
    assert.equal(actual[key], value, `Param ${key} mismatch`);
  }
});
```

**觸發（含附加參數說明）**：`Then 委派至 <ServiceClassName>，傳入相同參數（含 <extraParam>）`

```typescript
Then('委派至 {word}，傳入相同參數（含 {word}）', async function (this: UseCaseWorld, serviceClass: string, extraParam: string) {
  const spy = this.serviceSpy(serviceClass);
  assert.ok(spy.called, `${serviceClass} should have been called`);
  const actual = spy.lastArgs[0] as Record<string, unknown>;
  for (const [key, value] of Object.entries(this.useCaseParams)) {
    assert.equal(actual[key], value, `Param ${key} mismatch`);
  }
  // extraParam 在 Feature File 中可能是 snake_case（如 "app_id"）；
  // 轉換為 camelCase 以對應 this.useCaseParams 中已轉換的 key。
  const camelExtra = extraParam.replace(/_([a-z])/g, (_, c: string) => c.toUpperCase());
  assert.ok(camelExtra in actual, `Expected param ${camelExtra} to be present`);
});
```

**關鍵規則**：`this.useCaseParams` 在 Pattern A（Given）階段已完成 snake_case → camelCase 轉換與 ID 解析，因此 `actual` 中的 key 也應是 camelCase。`extraParam` 來自 Feature File（snake_case），使用前需同步轉換。

## Pattern B：結果回傳驗證

**觸發**：`And 回傳 Domain Service 的結果`

```typescript
Then('回傳 Domain Service 的結果', async function (this: UseCaseWorld) {
  expect(this.lastResult).not.toBeNull();
  expect(this.lastError).toBeNull();
});
```

## Pattern C：依序呼叫驗證

**觸發**：`Then 依序呼叫：<Service1> → <Service2> → ...`

```typescript
Then('依序呼叫：{string}', async function (this: UseCaseWorld, chain: string) {
  const expected = chain.split(' → ').map(s => s.trim());
  expect(this.serviceCallOrder).toEqual(expected);
});
```

## Pattern D：錯誤傳遞驗證

**觸發**：`Then 錯誤向上傳遞`

```typescript
Then('錯誤向上傳遞', async function (this: CustomWorld) {
  assert.notEqual(this.lastError, null, 'Expected an error to be propagated');
  assert.ok(this.lastError instanceof Error, 'Expected error to be an Error instance');
  assert.equal(this.lastResult, null, 'Expected no result when error propagated');
  // 關鍵：確保錯誤來自 Domain Service，不是 UseCase 骨架的 "Not implemented"
  // 紅燈階段 UseCase 骨架拋出 Not implemented，這不算是 Domain Service 的錯誤傳遞
  assert.ok(
    !this.lastError!.message.includes('Not implemented'),
    `Expected Domain Service error, got UseCase skeleton error: "${this.lastError!.message}"`,
  );
});
```

**關鍵規則**：必須排除 `Not implemented` 錯誤。紅燈階段 UseCase 骨架的 `throw new Error('Not implemented')` 會被 catch 存入 `lastError`，但這不代表 Domain Service 的錯誤被正確傳遞。加入此檢查確保紅燈時所有場景都失敗。

## Pattern E：Service 未呼叫驗證

**觸發**：`Then <ServiceClassName> 未被呼叫` / `And 未呼叫 <ServiceClassName>`

```typescript
Then('{string} 未被呼叫', async function (this: UseCaseWorld, serviceClass: string) {
  const spy = this.serviceSpy(serviceClass);
  expect(spy.called).toBe(false);
});
```
