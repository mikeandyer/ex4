import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果應為空物件', async function (this: CustomWorld) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const keys = Object.keys(result).filter((k) => k !== 'total');
  if (keys.length > 0) {
    throw new Error(`Expected empty object, got keys: ${keys.join(', ')}`);
  }
});
