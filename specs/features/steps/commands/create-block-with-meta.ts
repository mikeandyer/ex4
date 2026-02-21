import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 建立區塊，標題為 "([^"]+)"，meta 為 (\{.+\})$/, async function (this: CustomWorld, userName: string, title: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/blocks`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, meta: JSON.parse(metaJson) }),
  });

  this.lastResponse = response;
});
