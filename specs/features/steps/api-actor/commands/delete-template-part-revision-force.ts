import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除模板組件 {string} 的修訂版本 {string}，force 為 true', async function (this: CustomWorld, userName: string, partId: string, revisionId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realPartId = this.ids.get(partId) ?? partId;
  const realRevisionId = this.ids.get(revisionId) ?? revisionId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${encodeURIComponent(realPartId)}/revisions/${encodeURIComponent(realRevisionId)}?force=true`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
