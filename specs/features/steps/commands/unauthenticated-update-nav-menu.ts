import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新導覽選單 {string}，名稱為 {string}', async function (this: CustomWorld, menuId: string, name: string) {
  const resolvedId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menus/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
