import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆的 content 不為空', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const actual = item['content'];
    if (actual === null || actual === undefined || actual === '') {
      throw new Error(`Expected content to be non-empty, got ${actual}`);
    }
});
