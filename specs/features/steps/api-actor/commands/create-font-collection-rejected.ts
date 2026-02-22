import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 嘗試建立字型集合
 * @description 已認證用戶嘗試對唯讀端點發送 POST 請求（應被拒絕，回傳 method not allowed）
 * @example
 *   When 用戶 "Admin" 嘗試建立字型集合
 */
When('用戶 {string} 嘗試建立字型集合', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/font-collections`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      slug: 'test-collection',
      name: 'Test Collection',
    }),
  });

  this.lastResponse = response;
});
