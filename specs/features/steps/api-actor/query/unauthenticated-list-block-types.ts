import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢區塊類型列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/block-types`);

  this.lastResponse = response;
});
