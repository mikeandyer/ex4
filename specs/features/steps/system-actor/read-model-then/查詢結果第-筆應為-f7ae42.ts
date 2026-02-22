import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應為 {string}', async function (this: CustomWorld, param1: number, param2: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const typeOrId = item['type'] ?? item['id'] ?? item;
    if (String(typeOrId) !== String(param2)) {
      throw new Error(`Expected item to be ${param2}, got ${typeOrId}`);
    }
});
