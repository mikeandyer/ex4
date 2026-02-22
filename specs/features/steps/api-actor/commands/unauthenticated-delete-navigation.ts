import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除導航 {string}', async function (this: CustomWorld, navId: string) {
  const resolvedId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedId}`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
