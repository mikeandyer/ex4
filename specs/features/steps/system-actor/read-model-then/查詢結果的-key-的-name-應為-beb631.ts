import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 key {string} 的 name 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const tax = result[param1] as Record<string, unknown> | undefined;
  if (!tax) throw new Error(`Expected result to have key "${param1}"`);
  const actual = tax['name'];
  if (String(actual) !== String(param2)) {
    throw new Error(`Expected key "${param1}".name to be "${param2}", got "${actual}"`);
  }
});
