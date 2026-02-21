import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶更新分類 meta
When(/^用戶 "([^"]*)" 更新分類 "([^"]*)"，meta 為 (\{.*\})$/, async function (this: CustomWorld, userName: string, catId: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const id = this.ids.get(catId) ?? catId;
  const meta = JSON.parse(metaJson);
  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ meta }),
  });
  this.lastResponse = response;
});
