import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 更新用戶 "([^"]+)"，meta 為 (\{.+\})$/, async function (this: CustomWorld, actorName: string, userId: string, metaJson: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const id = this.ids.get(userId) ?? userId;
  const meta = JSON.parse(metaJson) as Record<string, unknown>;

  const response = await fetch(`${this.baseUrl}/api/users/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ meta }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
