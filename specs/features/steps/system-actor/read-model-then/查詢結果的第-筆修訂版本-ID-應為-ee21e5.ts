import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的第 {int} 筆修訂版本 ID 應為 {string}', async function (this: CustomWorld, param1: number, param2: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const actual = item['revisionId'] ?? item['revision_id'] ?? item['id'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected revision ID to be ${param2}, got ${actual}`);
    }
});
