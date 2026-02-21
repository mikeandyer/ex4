import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢模板組件 {string} 的修訂版本列表', async function (this: CustomWorld, partId: string) {
  const realId = this.ids.get(partId) ?? partId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${encodeURIComponent(realId)}/revisions`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
