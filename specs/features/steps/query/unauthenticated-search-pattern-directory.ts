import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋佈景模式目錄', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/pattern-directory-items`);
  this.lastResponse = response;
});
