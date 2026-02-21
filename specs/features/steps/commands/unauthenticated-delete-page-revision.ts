import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除頁面 {string} 的修訂版本 {string}', async function (this: CustomWorld, pageId: string, revisionId: string) {
  const parentDbId = this.ids.get(pageId) ?? pageId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/revisions/${revDbId}`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
