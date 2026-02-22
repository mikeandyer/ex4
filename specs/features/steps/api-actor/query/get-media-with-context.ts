import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢媒體 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, mediaId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(mediaId) ?? mediaId;
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
