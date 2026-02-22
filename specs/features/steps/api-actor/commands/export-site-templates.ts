import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 匯出區塊模板
 * @feature edit-site-export
 * @api POST /api/edit-site/export
 */
When('用戶 {string} 匯出區塊模板', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  // TODO: 發送已認證的匯出請求
  const response = await fetch(`${this.baseUrl}/api/edit-site/export`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
