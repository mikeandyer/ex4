import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢字型集合 {string}，context 為 {string}
 * @description 已認證用戶以指定 context 查詢單一字型集合
 * @example
 *   When 用戶 "Admin" 查詢字型集合 "google-fonts"，context 為 "view"
 */
When('用戶 {string} 查詢字型集合 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, slug: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/font-collections/${slug}?${params.toString()}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
