import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 刪除字型家族 {string} 的字型面 {string}
 * @description 已認證用戶發送 DELETE /api/font-families/{font_family_id}/font-faces/{id}，不帶 force 參數。
 *   此操作預期會因為字型面不支援回收桶而失敗。
 * @example
 *   When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "FC-001"
 */
When('用戶 {string} 刪除字型家族 {string} 的字型面 {string}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string, fontFaceAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const faceId = this.ids.get(fontFaceAlias) ?? fontFaceAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces/${faceId}`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
