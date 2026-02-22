import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('錯誤訊息應為 {string}', async function (this: CustomWorld, expectedMessage: string) {
  if (this.lastError === null) {
    throw new Error(`預期錯誤訊息 "${expectedMessage}"，但操作成功`);
  }
  const actual = this.lastError.message;
  if (actual !== expectedMessage) {
    throw new Error(`預期錯誤訊息 "${expectedMessage}"，實際為 "${actual}"`);
  }
});
