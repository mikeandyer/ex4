import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章列表，搜尋 {string}，排序為 {string}', async function (this: CustomWorld, keyword: string, orderby: string) {
  const params = new URLSearchParams({ search: keyword, orderby });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
