import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 建立用戶，username 為 "([^"]+)"，email 為 "([^"]+)"，password 為 "([^"]+)"，roles 為 (\[.+\])$/, async function (this: CustomWorld, actorName: string, username: string, email: string, password: string, rolesJson: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const roles = JSON.parse(rolesJson) as string[];

  const response = await fetch(`${this.baseUrl}/api/users`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ username, email, password, roles }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
  if (response.ok) {
    const data = this.queryResult as Record<string, unknown>;
    if (data.id) this.ids.set(username, data.id as string);
  }
});
