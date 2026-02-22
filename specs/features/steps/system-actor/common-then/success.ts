import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('操作成功', async function (this: CustomWorld) {
  if (this.lastError !== null) {
    throw new Error(`預期成功，但拋出例外：${this.lastError.message}`);
  }
});
