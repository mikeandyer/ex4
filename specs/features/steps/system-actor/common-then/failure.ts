import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('操作失敗', async function (this: CustomWorld) {
  if (this.lastError === null) {
    throw new Error('預期失敗，但操作成功');
  }
});
