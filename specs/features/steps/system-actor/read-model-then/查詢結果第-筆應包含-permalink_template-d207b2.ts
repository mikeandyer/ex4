import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應包含 permalink_template', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === 'permalink_template' || k === 'permalink_template' || k.toLowerCase() === 'permalink_template'.toLowerCase());
    if (!key || item[key] === undefined) {
      throw new Error(`Expected field permalink_template to exist`);
    }
});
