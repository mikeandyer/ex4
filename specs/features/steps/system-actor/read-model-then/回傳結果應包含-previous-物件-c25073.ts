import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('回傳結果應包含 previous 物件', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    if (!(result['previous']) || typeof result['previous'] !== 'object') {
      throw new Error(`Expected previous object to exist`);
    }
});
