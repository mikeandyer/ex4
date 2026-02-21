import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢字型集合 {string}
 * @description 已認證用戶查詢單一字型集合的詳細資訊（以 slug 查詢）
 * @example
 *   When 用戶 "Admin" 查詢字型集合 "google-fonts"
 */
When('用戶 {string} 查詢字型集合 {string}', async function (this: CustomWorld, userName: string, slug: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/font-collections/${slug}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
