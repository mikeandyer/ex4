import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('回傳結果的 id 應為 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['id'];
    if (String(actual) !== String(param1)) {
      throw new Error(`Expected id to be ${param1}, got ${actual}`);
    }
});
