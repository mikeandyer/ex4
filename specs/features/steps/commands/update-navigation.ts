import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新導航 {string}，標題為 {string}', async function (this: CustomWorld, userName: string, navId: string, title: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
