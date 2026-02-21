import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得全域樣式 {string} 的修訂版本 {string}', async function (this: CustomWorld, gsId: string, revisionId: string) {
  const gsDbId = this.ids.get(gsId) ?? gsId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/global-styles/${gsDbId}/revisions/${revDbId}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
