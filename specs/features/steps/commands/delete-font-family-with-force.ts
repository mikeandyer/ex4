import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 刪除字型家族 {string}，force 為 {word}
 * @description 已認證用戶刪除指定字型家族，帶 force 參數（true 或 false）
 * @example
 *   When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 true
 *   When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 false
 */
When('用戶 {string} 刪除字型家族 {string}，force 為 {word}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string, force: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const params = new URLSearchParams({ force });
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}?${params}`, {
    method: 'DELETE',
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
