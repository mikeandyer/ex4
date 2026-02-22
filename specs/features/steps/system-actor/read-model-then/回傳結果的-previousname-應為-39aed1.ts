import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('回傳結果的 previous.name 應為 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = (result['previous'] as Record<string, unknown>)?.['name'];
    if (String(actual) !== String(param1)) {
      throw new Error(`Expected previous.name to be ${param1}, got ${actual}`);
    }
});
