import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶刪除字型家族 {string} 的字型面 {string}
 * @description 未認證用戶發送 DELETE /api/font-families/{font_family_id}/font-faces/{id}，不帶 Authorization header。
 * @example
 *   When 未認證用戶刪除字型家族 "FF-001" 的字型面 "FC-001"
 */
When('未認證用戶刪除字型家族 {string} 的字型面 {string}', async function (this: CustomWorld, fontFamilyAlias: string, fontFaceAlias: string) {
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const faceId = this.ids.get(fontFaceAlias) ?? fontFaceAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces/${faceId}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
