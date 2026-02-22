import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章狀態 {string}', async function (this: CustomWorld, slug: string) {
  // When slug is empty, encodeURIComponent('') = '' produces a trailing-slash URL
  // which Next.js redirects to the list endpoint (200). Use a placeholder segment
  // so the [slug] handler receives it and returns 404 (not found), same as WordPress.
  const encoded = encodeURIComponent(slug) || '__empty__';
  const response = await fetch(`${this.baseUrl}/api/post-statuses/${encoded}`);
  this.lastResponse = response;
});
