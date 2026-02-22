import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應包含 pattern_id', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === 'pattern_id' || k === 'pattern_id' || k.toLowerCase() === 'pattern_id'.toLowerCase());
    if (!key || item[key] === undefined) {
      throw new Error(`Expected field pattern_id to exist`);
    }
});
