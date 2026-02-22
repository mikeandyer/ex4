import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢分類法 {string}', async function (this: CustomWorld, taxonomySlug: string) {
  const effectiveSlug = taxonomySlug === '' ? '__empty__' : taxonomySlug;
  const response = await fetch(`${this.baseUrl}/api/taxonomies/${effectiveSlug}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
