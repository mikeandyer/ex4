import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢媒體列表，slug 為 \[(.+)\]$/, async function (this: CustomWorld, slugStr: string) {
  const slugs = JSON.parse(`[${slugStr}]`) as string[];
  const params = new URLSearchParams({ slug: slugs.join(',') });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
