import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得備用導覽選單', async function (this: CustomWorld) {
  this.lastResponse = await fetch(`${this.baseUrl}/api/navigation-fallback`);
});
