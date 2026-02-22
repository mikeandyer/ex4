import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得目錄大小', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/site-health/directory-sizes`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
