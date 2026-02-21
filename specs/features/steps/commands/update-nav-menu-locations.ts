import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 更新導覽選單 "(.+)"，locations 為 (\[.+\])/, async function (this: CustomWorld, userName: string, menuId: string, locationsJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(menuId) ?? menuId;
  const locations = JSON.parse(locationsJson) as string[];

  const response = await fetch(`${this.baseUrl}/api/nav-menus/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ locations }),
  });

  this.lastResponse = response;
});
