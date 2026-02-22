import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 為字型家族 {string} 建立字型面但未提供 font_face_settings
 * @description 已認證用戶發送 POST /api/font-families/{font_family_id}/font-faces，body 中不包含 font_face_settings 欄位。
 * @example
 *   When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面但未提供 font_face_settings
 */
When('用戶 {string} 為字型家族 {string} 建立字型面但未提供 font_face_settings', async function (this: CustomWorld, userName: string, fontFamilyAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({}),
  });
  this.lastResponse = response;
});
