import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 is_multi 應為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['is_multi'];
    if (Boolean(actual) !== true) {
      throw new Error(`Expected is_multi to be true, got ${actual}`);
    }
});
