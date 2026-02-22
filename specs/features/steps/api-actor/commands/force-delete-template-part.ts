import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 永久刪除模板組件 {string}', async function (this: CustomWorld, userName: string, partId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(partId) ?? partId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${encodeURIComponent(realId)}?force=true`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
