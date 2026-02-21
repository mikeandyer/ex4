import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢全域樣式 {string} 的修訂版本列表', async function (this: CustomWorld, gsId: string) {
  const dbId = this.ids.get(gsId) ?? gsId;

  const response = await fetch(`${this.baseUrl}/api/global-styles/${dbId}/revisions`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
