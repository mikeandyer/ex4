import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除導覽選單 {string}', async function (this: CustomWorld, menuId: string) {
  const resolvedId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menus/${resolvedId}?force=true`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
