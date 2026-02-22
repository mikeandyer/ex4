import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢字型家族 {string} 的字型面列表
 * @description 未認證用戶發送 GET /api/font-families/{font_family_id}/font-faces，不帶 Authorization header。
 * @example
 *   When 未認證用戶查詢字型家族 "FF-001" 的字型面列表
 */
When('未認證用戶查詢字型家族 {string} 的字型面列表', async function (this: CustomWorld, fontFamilyAlias: string) {
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces`);
  this.lastResponse = response;
});
