import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 查詢用戶列表，篩選角色為 (\[.+\])$/, async function (this: CustomWorld, userName: string, rolesJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const roles = JSON.parse(rolesJson) as string[];
  const rolesParam = roles.map(r => `roles[]=${encodeURIComponent(r)}`).join('&');

  const response = await fetch(`${this.baseUrl}/api/users?${rolesParam}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
