import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果中選單位置 {string} 的 menu 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['menu'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected menu to be ${param1}, got ${actual}`);
    }
});
