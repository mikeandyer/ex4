import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶建立分類（名稱 + meta JSON）
When(/^用戶 "([^"]*)" 建立分類，名稱為 "([^"]*)"，meta 為 (\{.*\})$/, async function (this: CustomWorld, userName: string, name: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  const meta = JSON.parse(metaJson);
  const response = await fetch(`${this.baseUrl}/api/categories`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ name, meta }),
  });
  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) {
      this.ids.set(data.name, data.id);
    }
  }
});
