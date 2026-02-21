import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢字型家族 {string}，context 為 {string}
 * @description 已認證用戶查詢特定字型家族，帶 context 參數
 * @example
 *   When 用戶 "Dave" 查詢字型家族 "FF-001"，context 為 "view"
 */
When('用戶 {string} 查詢字型家族 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}?${params}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
