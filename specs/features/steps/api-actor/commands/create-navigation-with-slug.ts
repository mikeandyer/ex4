import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立導航，標題為 {string}，slug 為 {string}', async function (this: CustomWorld, userName: string, title: string, slug: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/navigations`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, slug }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
