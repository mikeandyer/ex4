import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 建立用戶，username 為 "([^"]+)"，email 為 "([^"]+)"，password 為 "([^"]+)"，meta 為 (\{.+\})$/, async function (this: CustomWorld, actorName: string, username: string, email: string, password: string, metaJson: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const meta = JSON.parse(metaJson) as Record<string, unknown>;

  const response = await fetch(`${this.baseUrl}/api/users`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ username, email, password, meta }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
  if (response.ok) {
    const data = this.queryResult as Record<string, unknown>;
    if (data.id) this.ids.set(username, data.id as string);
  }
});
