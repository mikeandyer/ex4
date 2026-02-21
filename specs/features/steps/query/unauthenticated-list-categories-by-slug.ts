import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（slug 篩選）
When(/^未認證用戶查詢分類列表，slug 為 \[([^\]]*)\]$/, async function (this: CustomWorld, slugsStr: string) {
  const slugs = slugsStr
    .split(',')
    .map((s) => s.trim().replace(/^"|"$/g, ''))
    .filter((s) => s.length > 0);
  const params = new URLSearchParams({ slug: slugs.join(',') });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
