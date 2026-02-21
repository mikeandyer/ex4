import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章狀態列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/post-statuses`);
  this.lastResponse = response;
});
