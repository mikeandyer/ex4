import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得導航 {string}', async function (this: CustomWorld, navId: string) {
  const navDbId = this.ids.get(navId) ?? navId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/navigations/${navDbId}`);
});
