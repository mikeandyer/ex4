import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除選單項目 {string}', async function (this: CustomWorld, itemId: string) {
  const resolvedId = this.ids.get(itemId) ?? itemId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedId}?force=true`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
