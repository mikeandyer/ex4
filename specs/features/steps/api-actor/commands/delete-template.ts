import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除範本 {string}', async function (this: CustomWorld, userName: string, templateId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(templateId) ?? templateId;
  const response = await fetch(`${this.baseUrl}/api/templates/${encodeURIComponent(realId)}`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
