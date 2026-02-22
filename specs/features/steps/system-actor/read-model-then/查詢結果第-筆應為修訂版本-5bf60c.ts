import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應為修訂版本 {string}', async function (this: CustomWorld, param1: number, param2: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? (result as Record<string, unknown>).items ?? []);
    const arr = Array.isArray(items) ? items : [];
    const item = arr[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const actual = item['id'];
    if (param2 !== undefined && param2 !== null && String(actual) !== String(param2)) {
      throw new Error(`Expected id to be ${param2}, got ${actual}`);
    }
});
