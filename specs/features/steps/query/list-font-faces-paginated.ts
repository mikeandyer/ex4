import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢字型家族 {string} 的字型面列表，page 為 {int}，per_page 為 {int}
 * @description 已認證用戶發送 GET /api/font-families/{font_family_id}/font-faces?page={page}&per_page={per_page}。
 * @example
 *   When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表，page 為 1，per_page 為 5
 */
When('用戶 {string} 查詢字型家族 {string} 的字型面列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string, page: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const params = new URLSearchParams({ page: String(page), per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces?${params}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
