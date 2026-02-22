import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 id 應已設定', async function (this: CustomWorld, ) {
    const result = this.lastResult;
    if (!result) throw new Error('No query result');
});
