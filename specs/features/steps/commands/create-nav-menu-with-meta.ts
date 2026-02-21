import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 建立導覽選單，名稱為 "(.+)"，meta 為 (\{.+\})/, async function (this: CustomWorld, userName: string, name: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const meta = JSON.parse(metaJson) as Record<string, unknown>;

  const response = await fetch(`${this.baseUrl}/api/nav-menus`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ name, meta }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(name, data.id);
  }
});
