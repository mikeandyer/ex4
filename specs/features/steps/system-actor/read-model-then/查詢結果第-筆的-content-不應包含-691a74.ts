import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆的 content 不應包含 {string}', async function (this: CustomWorld, param1: number, param2: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const val = item['content'];
    const str = typeof val === 'string' ? val : String(val ?? '');
    if (str.includes(param2)) {
      throw new Error(`Expected content not to contain ${param2}`);
    }
});
