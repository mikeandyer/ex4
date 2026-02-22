import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('回傳結果的 deleted 應為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['deleted'];
    if (Boolean(actual) !== true) {
      throw new Error(`Expected deleted to be ${true}, got ${actual}`);
    }
});
