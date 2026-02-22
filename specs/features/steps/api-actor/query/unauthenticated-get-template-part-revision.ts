import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得模板組件 {string} 的修訂版本 {string}', async function (this: CustomWorld, partId: string, revisionId: string) {
  const realPartId = this.ids.get(partId) ?? partId;
  const realRevisionId = this.ids.get(revisionId) ?? revisionId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${encodeURIComponent(realPartId)}/revisions/${realRevisionId}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
