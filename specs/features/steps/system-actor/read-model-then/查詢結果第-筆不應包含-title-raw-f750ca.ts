import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆不應包含 title raw', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const key = Object.keys(item).find((k) => k === 'title_raw' || k === 'title raw' || k.replace(/_/g, ' ') === 'title raw');
    if (key && item[key] !== undefined) {
      throw new Error(`Expected field title raw not to exist`);
    }
});
