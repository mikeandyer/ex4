import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 永久刪除媒體 {string}', async function (this: CustomWorld, userName: string, mediaId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(mediaId) ?? mediaId;

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}?force=true`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
