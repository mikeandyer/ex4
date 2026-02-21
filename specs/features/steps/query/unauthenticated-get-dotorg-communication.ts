import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得 dotorg 通訊測試結果', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/site-health/tests/dotorg-communication`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
