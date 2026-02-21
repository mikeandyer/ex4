import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶更新分類名稱
When('用戶 {string} 更新分類 {string}，名稱為 {string}', async function (this: CustomWorld, userName: string, catId: string, name: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const id = this.ids.get(catId) ?? catId;
  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ name }),
  });
  this.lastResponse = response;
});
