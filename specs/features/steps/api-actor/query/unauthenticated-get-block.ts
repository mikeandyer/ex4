import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢區塊 {string}', async function (this: CustomWorld, blockId: string) {
  const dbId = this.ids.get(blockId) ?? blockId;

  const response = await fetch(`${this.baseUrl}/api/blocks/${dbId}`);

  this.lastResponse = response;
});
