import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導航列表，context 為 {string}', async function (this: CustomWorld, context: string) {
  const url = new URL(`${this.baseUrl}/api/navigations`);
  url.searchParams.set('context', context);

  this.lastResponse = await fetch(url.toString());
});
