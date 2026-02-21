import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢字型家族列表，排序為 {string} 順序為 {string}
 * @description 已認證用戶查詢字型家族列表，帶排序參數
 * @example
 *   When 用戶 "Dave" 查詢字型家族列表，排序為 "id" 順序為 "asc"
 */
When('用戶 {string} 查詢字型家族列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, userName: string, orderby: string, order: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const params = new URLSearchParams({ orderby, order });
  const response = await fetch(`${this.baseUrl}/api/font-families?${params}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
