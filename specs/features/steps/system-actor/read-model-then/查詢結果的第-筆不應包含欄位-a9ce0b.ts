import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的第 {int} 筆不應包含欄位 {string}、{string}、{string}、{string}', async function (this: CustomWorld, param1: number, param2: string, param3: string, param4: string, param5: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    if (param2 in item && item[param2] !== undefined) throw new Error(`Expected field ${param2} not to exist`);
    if (param3 in item && item[param3] !== undefined) throw new Error(`Expected field ${param3} not to exist`);
    if (param4 in item && item[param4] !== undefined) throw new Error(`Expected field ${param4} not to exist`);
    if (param5 in item && item[param5] !== undefined) throw new Error(`Expected field ${param5} not to exist`);
});
