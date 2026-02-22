import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 刪除字型家族 {string}
 * @description 已認證用戶刪除指定字型家族（不帶 force 參數）
 * @example
 *   When 用戶 "Admin" 刪除字型家族 "FF-001"
 */
When('用戶 {string} 刪除字型家族 {string}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}`, {
    method: 'DELETE',
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
