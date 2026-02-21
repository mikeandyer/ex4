import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢字型家族列表，page 為 {int}，per_page 為 {int}
 * @description 已認證用戶查詢字型家族列表，帶分頁參數
 * @example
 *   When 用戶 "Dave" 查詢字型家族列表，page 為 1，per_page 為 5
 */
When('用戶 {string} 查詢字型家族列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, page: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const params = new URLSearchParams({ page: String(page), per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/font-families?${params}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
