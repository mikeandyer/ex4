import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶更新側邊欄 "([^"]*)"，widgets 為 \[(.*?)\]$/, async function (this: CustomWorld, sidebarId: string, widgetsRaw: string) {
  const widgets = widgetsRaw
    ? widgetsRaw.split(',').map(s => s.trim().replace(/"/g, ''))
    : [];

  const response = await fetch(`${this.baseUrl}/api/sidebars/${encodeURIComponent(sidebarId)}`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ widgets }),
  });
  this.lastResponse = response;
});
