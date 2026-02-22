import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢字型家族列表
 * @description 已認證用戶查詢字型家族列表
 * @example
 *   When 用戶 "Dave" 查詢字型家族列表
 */
When('用戶 {string} 查詢字型家族列表', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const response = await fetch(`${this.baseUrl}/api/font-families`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
