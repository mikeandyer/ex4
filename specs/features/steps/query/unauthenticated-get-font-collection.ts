import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢字型集合 {string}
 * @description 未認證用戶嘗試查詢單一字型集合（不帶 Authorization header）
 * @example
 *   When 未認證用戶查詢字型集合 "google-fonts"
 */
When('未認證用戶查詢字型集合 {string}', async function (this: CustomWorld, slug: string) {
  const response = await fetch(`${this.baseUrl}/api/font-collections/${slug}`);
  this.lastResponse = response;
});
