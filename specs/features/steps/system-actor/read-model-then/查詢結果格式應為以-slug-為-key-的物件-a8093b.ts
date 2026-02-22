import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果格式應為以 slug 為 key 的物件', async function (this: CustomWorld, ) {
    const result = this.lastResult;
    if (!result) throw new Error('No query result');
});
