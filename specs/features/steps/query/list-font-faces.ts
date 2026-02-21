import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢字型家族 {string} 的字型面列表
 * @description 已認證用戶發送 GET /api/font-families/{font_family_id}/font-faces。
 * @example
 *   When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
 */
When('用戶 {string} 查詢字型家族 {string} 的字型面列表', async function (this: CustomWorld, userName: string, fontFamilyAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
