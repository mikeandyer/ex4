import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果不應包含 slug {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | { items?: { slug?: string }[] } | null;
  if (!result) throw new Error('No query result');
  const items = (result['items'] ?? result) as { slug?: string }[];
  const arr = Array.isArray(items) ? items : [];
  const found = arr.some((item) => String(item?.slug ?? item) === param1);
  if (found) {
    throw new Error(`Expected result to NOT contain slug "${param1}", got ${JSON.stringify(arr)}`);
  }
});
