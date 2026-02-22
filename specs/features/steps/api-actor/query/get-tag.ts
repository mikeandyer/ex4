import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢標籤 {string}', async function (this: CustomWorld, userName: string, tagId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(tagId) ?? tagId;
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
