import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 use_smilies 應為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['use_smilies'];
    if (Boolean(actual) !== true) {
      throw new Error(`Expected use_smilies to be true, got ${actual}`);
    }
});
