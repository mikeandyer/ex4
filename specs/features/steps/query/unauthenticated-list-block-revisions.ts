import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢區塊 {string} 的修訂版本列表', async function (this: CustomWorld, blockId: string) {
  const parentDbId = this.ids.get(blockId) ?? blockId;

  const response = await fetch(`${this.baseUrl}/api/blocks/${parentDbId}/revisions`);

  this.lastResponse = response;
});
