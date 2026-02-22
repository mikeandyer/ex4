import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 的 ID 為 {string}', async function (this: CustomWorld, userName: string, userIdRef: string) {
  const userId = this.ids.get(userName) ?? userName;
  this.ids.set(userIdRef, userId);
});
