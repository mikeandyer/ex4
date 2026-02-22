import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果 {string} 的 date_floating 應為 false', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['date_floating'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected date_floating to be ${param1}, got ${actual}`);
    }
});
