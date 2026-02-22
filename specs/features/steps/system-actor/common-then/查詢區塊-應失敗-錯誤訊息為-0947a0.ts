import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('查詢區塊 {string} 應失敗，錯誤訊息為 {string}', async function (this: CustomWorld, _blockRef: string, expectedMessage: string) {
  if (this.lastError === null) {
    throw new Error(`預期失敗，錯誤訊息 "${expectedMessage}"，但操作成功`);
  }
  const actual = this.lastError.message;
  if (actual !== expectedMessage) {
    throw new Error(`預期錯誤訊息 "${expectedMessage}"，實際為 "${actual}"`);
  }
});
