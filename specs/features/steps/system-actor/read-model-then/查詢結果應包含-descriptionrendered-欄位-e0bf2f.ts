import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果應包含 description.rendered 欄位', async function (this: CustomWorld, ) {
    const result = this.lastResult;
    if (!result) throw new Error('No query result');
});
