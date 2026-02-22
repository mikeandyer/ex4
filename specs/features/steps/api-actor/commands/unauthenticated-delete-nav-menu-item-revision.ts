import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除選單項目 {string} 的修訂版本 {string}', async function (this: CustomWorld, itemId: string, revisionId: string) {
  const resolvedItemId = this.ids.get(itemId) ?? itemId;
  const resolvedRevisionId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/revisions/${resolvedRevisionId}?force=true`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
