import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢標籤列表，slug 為 \[(.*)\]$/, async function (this: CustomWorld, slugList: string) {
  const slugs = slugList.split(',').map(s => s.trim().replace(/^"|"$/g, '')).filter(Boolean);
  const params = new URLSearchParams({ slug: slugs.join(',') });
  const response = await fetch(`${this.baseUrl}/api/tags?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
