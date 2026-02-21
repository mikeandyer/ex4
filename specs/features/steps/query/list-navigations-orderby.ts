import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導航列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, orderby: string, order: string) {
  const url = new URL(`${this.baseUrl}/api/navigations`);
  url.searchParams.set('orderby', orderby);
  url.searchParams.set('order', order);

  this.lastResponse = await fetch(url.toString());
});
