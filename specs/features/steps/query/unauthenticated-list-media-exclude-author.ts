import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，排除作者 {string}', async function (this: CustomWorld, authorName: string) {
  const authorDbId = this.ids.get(authorName) ?? authorName;
  const params = new URLSearchParams({ author_exclude: authorDbId });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
