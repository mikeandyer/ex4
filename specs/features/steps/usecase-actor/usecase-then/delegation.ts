// UseCase-Then Pattern A: 委派驗證
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Then-Handler.core.md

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
// extraParam from the feature file may be snake_case (e.g. "app_id"); convert to
// camelCase to match the command interface keys stored in this.useCaseParams.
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
