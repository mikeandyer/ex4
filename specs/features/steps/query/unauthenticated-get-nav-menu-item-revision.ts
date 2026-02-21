import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得選單項目 {string} 的修訂版本 {string}', async function (this: CustomWorld, itemId: string, revisionId: string) {
  const itemDbId = this.ids.get(itemId) ?? itemId;
  const revisionDbId = this.ids.get(revisionId) ?? revisionId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menu-items/${itemDbId}/revisions/${revisionDbId}`);
});
