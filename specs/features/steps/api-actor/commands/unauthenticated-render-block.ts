import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶渲染區塊 {string}', async function (this: CustomWorld, blockName: string) {
  const response = await fetch(`${this.baseUrl}/api/block-renderer/${encodeURIComponent(blockName)}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  });

  this.lastResponse = response;
});
