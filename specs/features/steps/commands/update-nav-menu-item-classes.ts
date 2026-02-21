import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 更新選單項目 "(.+)"，classes 為 (\[.+\])/, async function (this: CustomWorld, userName: string, itemId: string, classesJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(itemId) ?? itemId;
  const classes = JSON.parse(classesJson) as string[];

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ classes }),
  });

  this.lastResponse = response;
});
