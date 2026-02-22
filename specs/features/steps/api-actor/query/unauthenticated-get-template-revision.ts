import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得範本 {string} 的修訂版本 {string}', async function (this: CustomWorld, templateId: string, revisionId: string) {
  const realTemplateId = this.ids.get(templateId) ?? templateId;
  const realRevisionId = this.ids.get(revisionId) ?? revisionId;
  const response = await fetch(`${this.baseUrl}/api/templates/${encodeURIComponent(realTemplateId)}/revisions/${realRevisionId}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
