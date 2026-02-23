import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 content_disposition 應包含 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['content_disposition'];
    if (param1 !== undefined && param1 !== null && !String(actual).includes(param1)) {
      throw new Error(`Expected content_disposition to contain ${param1}, got ${actual}`);
    }
});
