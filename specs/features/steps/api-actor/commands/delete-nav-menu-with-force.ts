import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除導覽選單 {string}，force 為 true', async function (this: CustomWorld, userName: string, menuId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menus/${resolvedId}?force=true`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
