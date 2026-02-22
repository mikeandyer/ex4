import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢文章列表，slug 為 \[(.+?)\]$/, async function (this: CustomWorld, slugRaw: string) {
  const slugs = slugRaw.split(',').map(s => s.trim().replace(/"/g, ''));

  const params = new URLSearchParams({ slug: slugs.join(',') });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
