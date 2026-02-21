import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除區塊 {string} 的修訂版本 {string}', async function (this: CustomWorld, blockId: string, revisionId: string) {
  const parentDbId = this.ids.get(blockId) ?? blockId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/blocks/${parentDbId}/revisions/${revDbId}`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
