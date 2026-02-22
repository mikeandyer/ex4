import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得網站設定', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/settings`);
  this.lastResponse = response;
});
