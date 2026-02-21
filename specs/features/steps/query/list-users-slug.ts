import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢用戶列表，slug 為 (\[.+\])$/, async function (this: CustomWorld, slugJson: string) {
  const slugs = JSON.parse(slugJson) as string[];
  const slugParam = slugs.map(s => `slug[]=${encodeURIComponent(s)}`).join('&');

  const response = await fetch(`${this.baseUrl}/api/users?${slugParam}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
