import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶刪除分類（不帶 force 參數）
When('用戶 {string} 刪除分類 {string}', async function (this: CustomWorld, userName: string, catId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const id = this.ids.get(catId) ?? catId;
  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
