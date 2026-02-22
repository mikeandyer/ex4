import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('查詢結果第 {int} 筆的 author_block_rating 應為 {int}', async function (this: CustomWorld, param1: number, param2: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const actual = item['author_block_rating'];
    if (Number(actual) !== param2) {
      throw new Error(`Expected author_block_rating to be ${param2}, got ${actual}`);
    }
});
