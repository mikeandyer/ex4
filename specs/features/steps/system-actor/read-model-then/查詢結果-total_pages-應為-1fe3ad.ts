import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果 total_pages 應為 {int}', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['total'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected total to be ${param1}, got ${actual}`);
    }
});
