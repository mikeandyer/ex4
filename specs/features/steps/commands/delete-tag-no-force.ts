import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除標籤 {string}，force 為 false', async function (this: CustomWorld, userName: string, tagId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(tagId) ?? tagId;
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}?force=false`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
