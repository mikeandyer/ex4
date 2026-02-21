import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 未認證用戶刪除字型家族 {string}
 * @description 未認證用戶刪除指定字型家族（不帶 Authorization header）
 * @example
 *   When 未認證用戶刪除字型家族 "FF-001"
 */
When('未認證用戶刪除字型家族 {string}', async function (this: CustomWorld, fontFamilyAlias: string) {
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
