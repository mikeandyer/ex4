import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除範本 {string} 的修訂版本 {string}，force 為 true', async function (this: CustomWorld, userName: string, templateId: string, revisionId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realTemplateId = this.ids.get(templateId) ?? templateId;
  const realRevisionId = this.ids.get(revisionId) ?? revisionId;
  const response = await fetch(`${this.baseUrl}/api/templates/${encodeURIComponent(realTemplateId)}/revisions/${encodeURIComponent(realRevisionId)}?force=true`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
