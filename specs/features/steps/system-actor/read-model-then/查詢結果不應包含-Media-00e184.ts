import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('查詢結果不應包含 Media {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | { items?: { id?: string }[] } | null;
  if (!result) throw new Error('No query result');
  const items = (result['items'] ?? result) as { id?: string }[];
  const arr = Array.isArray(items) ? items : [];
  const expectedId = this.ids.get(param1) ?? param1;
  const found = arr.some((item) => String(item?.id ?? item) === expectedId);
  if (found) {
    throw new Error(`Expected result to NOT contain Media "${param1}" (${expectedId}), got ${JSON.stringify(arr)}`);
  }
});
