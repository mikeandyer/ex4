import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的第 {int} 筆應包含欄位 {string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}', async function (this: CustomWorld, param1: number, param2: string, param3: string, param4: string, param5: string, param6: string, param7: string, param8: string, param9: string, param10: string, param11: string, param12: string, param13: string) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    if (!(param2 in item) || item[param2] === undefined) throw new Error(`Expected field ${param2} to exist`);
    if (!(param3 in item) || item[param3] === undefined) throw new Error(`Expected field ${param3} to exist`);
    if (!(param4 in item) || item[param4] === undefined) throw new Error(`Expected field ${param4} to exist`);
    if (!(param5 in item) || item[param5] === undefined) throw new Error(`Expected field ${param5} to exist`);
    if (!(param6 in item) || item[param6] === undefined) throw new Error(`Expected field ${param6} to exist`);
    if (!(param7 in item) || item[param7] === undefined) throw new Error(`Expected field ${param7} to exist`);
    if (!(param8 in item) || item[param8] === undefined) throw new Error(`Expected field ${param8} to exist`);
    if (!(param9 in item) || item[param9] === undefined) throw new Error(`Expected field ${param9} to exist`);
    if (!(param10 in item) || item[param10] === undefined) throw new Error(`Expected field ${param10} to exist`);
    if (!(param11 in item) || item[param11] === undefined) throw new Error(`Expected field ${param11} to exist`);
    if (!(param12 in item) || item[param12] === undefined) throw new Error(`Expected field ${param12} to exist`);
    if (!(param13 in item) || item[param13] === undefined) throw new Error(`Expected field ${param13} to exist`);
});
