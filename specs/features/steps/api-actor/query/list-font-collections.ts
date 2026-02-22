import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢字型集合列表
 * @description 已認證用戶查詢所有已註冊的字型集合列表
 * @example
 *   When 用戶 "Admin" 查詢字型集合列表
 */
When('用戶 {string} 查詢字型集合列表', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/font-collections`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
