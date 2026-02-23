import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果應包含 slug {string} 的分類法', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const tax = result[param1];
  if (!tax) {
    throw new Error(`Expected result to contain taxonomy with slug "${param1}", got keys: ${Object.keys(result).filter((k) => k !== 'total').join(', ')}`);
  }
});
