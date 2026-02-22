import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 透過 \/me 端點更新用戶資料，roles 為 (\[.+\])$/, async function (this: CustomWorld, actorName: string, rolesJson: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const roles = JSON.parse(rolesJson) as string[];

  const response = await fetch(`${this.baseUrl}/api/users/me`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ roles }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
