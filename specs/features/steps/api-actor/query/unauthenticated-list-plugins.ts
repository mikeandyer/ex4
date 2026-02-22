import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢外掛列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/plugins`);

  this.lastResponse = response;
});
