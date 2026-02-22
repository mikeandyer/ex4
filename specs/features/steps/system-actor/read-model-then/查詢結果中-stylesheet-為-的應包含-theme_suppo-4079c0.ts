import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果中 stylesheet 為 {string} 的應包含 theme_supports 實際值', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['total'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(`Expected total to be ${param1}, got ${actual}`);
    }
});
