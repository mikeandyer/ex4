import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]*)" 更新側邊欄 "([^"]*)"，widgets 為 \[(.*?)\]$/, async function (this: CustomWorld, userName: string, sidebarId: string, widgetsRaw: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const widgets = widgetsRaw
    ? widgetsRaw.split(',').map(s => s.trim().replace(/"/g, ''))
    : [];

  const response = await fetch(`${this.baseUrl}/api/sidebars/${encodeURIComponent(sidebarId)}`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ widgets }),
  });
  this.lastResponse = response;
});
