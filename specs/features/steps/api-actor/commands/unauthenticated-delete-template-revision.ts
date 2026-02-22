import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除範本 {string} 的修訂版本 {string}', async function (this: CustomWorld, templateId: string, revisionId: string) {
  const realTemplateId = this.ids.get(templateId) ?? templateId;
  const realRevisionId = this.ids.get(revisionId) ?? revisionId;
  const response = await fetch(`${this.baseUrl}/api/templates/${realTemplateId}/revisions/${realRevisionId}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
