import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面 {string}，密碼為 {string}', async function (this: CustomWorld, pageId: string, password: string) {
  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';
  const params = new URLSearchParams({ password });

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
