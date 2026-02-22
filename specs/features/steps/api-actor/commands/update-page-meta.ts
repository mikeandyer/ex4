import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新頁面 {string}，meta 為 {string}', async function (this: CustomWorld, userName: string, pageId: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';
  const meta = JSON.parse(metaJson);

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ meta }),
  });

  this.lastResponse = response;
});

When(/^用戶 "([^"]+)" 更新頁面 "([^"]+)"，meta 為 (\{.+\})$/, async function (this: CustomWorld, userName: string, pageId: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';
  const meta = JSON.parse(metaJson);
  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ meta }),
  });
  this.lastResponse = response;
});
