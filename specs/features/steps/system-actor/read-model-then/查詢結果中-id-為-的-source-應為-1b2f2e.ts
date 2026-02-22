import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('查詢結果中 id 為 {string} 的 source 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const result = this.lastResult as { items?: Array<Record<string, unknown>> } | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items.find((x: Record<string, unknown>) => String(x.id) === String(param1));
    if (!item) throw new Error(`No item with id ${param1} in result`);
    const actual = item['source'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected source to be ${param2}, got ${actual}`);
    }
});
