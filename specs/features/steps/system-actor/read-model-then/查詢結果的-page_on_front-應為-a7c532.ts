import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 page_on_front 應為 {int}', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['page_on_front'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected page_on_front to be ${param1}, got ${actual}`);
    }
});
