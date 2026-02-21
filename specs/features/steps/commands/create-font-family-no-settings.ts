import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 建立字型家族但未提供 font_family_settings
 * @description 已認證用戶建立字型家族但不提供 font_family_settings 欄位
 * @example
 *   When 用戶 "Admin" 建立字型家族但未提供 font_family_settings
 */
When('用戶 {string} 建立字型家族但未提供 font_family_settings', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const response = await fetch(`${this.baseUrl}/api/font-families`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({}),
  });
  this.lastResponse = response;
});
