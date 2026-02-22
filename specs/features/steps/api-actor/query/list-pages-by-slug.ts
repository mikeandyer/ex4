import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，slug 為 {string}', async function (this: CustomWorld, slugJson: string) {
  const slugs: string[] = JSON.parse(slugJson);
  const params = new URLSearchParams();
  for (const slug of slugs) {
    params.append('slug[]', slug);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When(/^未認證用戶查詢頁面列表，slug 為 (\[.+\])$/, async function (this: CustomWorld, slugJson: string) {
  const slugs: string[] = JSON.parse(slugJson);
  const params = new URLSearchParams();
  for (const slug of slugs) {
    params.append('slug[]', slug);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
