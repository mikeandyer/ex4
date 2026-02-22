import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 wordpress_size 的 size 應為 {int}', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const obj = result['wordpress_size'] as Record<string, unknown>;
    const actual = obj?.['size'];
    if (Number(actual) !== param1) {
      throw new Error(`Expected wordpress_size.size to be ${param1}, got ${actual}`);
    }
});
