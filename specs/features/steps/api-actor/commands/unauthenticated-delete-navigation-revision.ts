import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除導航 {string} 的修訂版本 {string}', async function (this: CustomWorld, navId: string, revisionId: string) {
  const resolvedNavId = this.ids.get(navId) ?? navId;
  const resolvedRevisionId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedNavId}/revisions/${resolvedRevisionId}?force=true`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
