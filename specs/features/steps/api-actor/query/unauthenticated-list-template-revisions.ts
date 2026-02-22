import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢範本 {string} 的修訂版本列表', async function (this: CustomWorld, templateId: string) {
  const realId = this.ids.get(templateId) ?? templateId;
  const response = await fetch(`${this.baseUrl}/api/templates/${encodeURIComponent(realId)}/revisions`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
