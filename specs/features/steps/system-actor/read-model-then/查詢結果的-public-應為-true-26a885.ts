import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 public 應為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['public'];
    if (Boolean(actual) !== true) {
      throw new Error(`Expected public to be true, got ${actual}`);
    }
});
