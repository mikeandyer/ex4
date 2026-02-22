import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 永久刪除導航 {string}', async function (this: CustomWorld, userName: string, navId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedId}?force=true`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
