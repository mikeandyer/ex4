import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('系統查詢導航 {string} 的存取權限應失敗，錯誤訊息為 {string}', async function (this: CustomWorld, _navRef: string, expectedMessage: string) {
  if (this.lastError === null) {
    throw new Error(`預期失敗，錯誤訊息 "${expectedMessage}"，但操作成功`);
  }
  const actual = this.lastError.message;
  if (actual !== expectedMessage) {
    throw new Error(`預期錯誤訊息 "${expectedMessage}"，實際為 "${actual}"`);
  }
});
