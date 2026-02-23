import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Then('回傳結果的 parent 應為 {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const actual = result['parent'] as string;
  const expected = this.ids.get(param1) ?? postRefToUuid(param1);
  if (String(actual) !== String(expected)) {
    throw new Error(`Expected parent to be ${param1} (${expected}), got ${actual}`);
  }
});
