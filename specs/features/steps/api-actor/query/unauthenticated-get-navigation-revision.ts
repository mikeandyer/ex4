import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得導航 {string} 的修訂版本 {string}', async function (this: CustomWorld, navId: string, revisionId: string) {
  const navDbId = this.ids.get(navId) ?? navId;
  const revisionDbId = this.ids.get(revisionId) ?? revisionId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/navigations/${navDbId}/revisions/${revisionDbId}`);
});
