import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢區塊模式分類列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/block-pattern-categories`);

  this.lastResponse = response;
});
