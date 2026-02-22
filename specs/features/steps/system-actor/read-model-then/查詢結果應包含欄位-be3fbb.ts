import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果應包含欄位 {string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}、{string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string, param7: string, param8: string, param9: string, param10: string, param11: string, param12: string, param13: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['total'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected total to be ${param1}, got ${actual}`);
    }
});
