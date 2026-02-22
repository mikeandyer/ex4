import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('回傳結果應包含 deleted 為 true', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    if (result['deleted'] !== true) {
      throw new Error(`Expected deleted to be true, got ${result['deleted']}`);
    }
});
