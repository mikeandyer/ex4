import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得導航 {string}，context 為 {string}', async function (this: CustomWorld, navId: string, context: string) {
  const navDbId = this.ids.get(navId) ?? navId;

  const url = new URL(`${this.baseUrl}/api/navigations/${navDbId}`);
  url.searchParams.set('context', context);

  this.lastResponse = await fetch(url.toString());
});
