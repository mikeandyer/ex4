import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶還原頁面 {string}', async function (this: CustomWorld, pageId: string) {
  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}/restore`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
  });

  this.lastResponse = response;
});
