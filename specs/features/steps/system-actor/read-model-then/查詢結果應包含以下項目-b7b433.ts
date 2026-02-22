import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果應包含以下項目：', async function (this: CustomWorld, ) {
    const result = this.lastResult;
    if (!result) throw new Error('No query result');
});
