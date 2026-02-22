import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 is_dynamic 應為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['is_dynamic'];
    if (Boolean(actual) !== true) {
      throw new Error(`Expected is_dynamic to be true, got ${actual}`);
    }
});
