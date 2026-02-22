import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應包含 viewport_width', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === 'viewport_width' || k === 'viewport_width' || k.toLowerCase() === 'viewport_width'.toLowerCase());
    if (!key || item[key] === undefined) {
      throw new Error(`Expected field viewport_width to exist`);
    }
});
