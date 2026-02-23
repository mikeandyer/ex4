import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { revisionRefToUuid } from '../helpers/post-given-helper';

Then('回傳結果的 id 應為 {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const actual = result['id'] as string;
  const expected = this.ids.get(param1) ?? revisionRefToUuid(param1);
  if (String(actual) !== String(expected)) {
    throw new Error(`Expected id to be ${param1} (${expected}), got ${actual}`);
  }
});
