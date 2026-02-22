import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('分頁結果第一個導覽選單應為 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[0] as Record<string, unknown>;
    if (!item) throw new Error('No item at index 0');
    const id = item['id'] ?? item;
    if (String(id) !== String(param1)) {
      throw new Error(`Expected first item to be ${param1}, got ${id}`);
    }
});
