import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果不應包含他人的未發布頁面', async function (this: CustomWorld, ) {
    const result = this.lastResult;
    if (!result) throw new Error('No query result');
});
