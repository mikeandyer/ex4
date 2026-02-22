import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 wordpress_size 的 debug 應為 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const obj = result['wordpress_size'] as Record<string, unknown>;
    const actual = obj?.['debug'];
    if (String(actual) !== String(param1)) {
      throw new Error(`Expected wordpress_size.debug to be ${param1}, got ${actual}`);
    }
});
