import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 查詢用戶列表，exclude 為 (\[.+\])$/, async function (this: CustomWorld, userName: string, excludeJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const ids = JSON.parse(excludeJson) as string[];
  const resolvedIds = ids.map(id => this.ids.get(id) ?? id);
  const excludeParam = resolvedIds.map(id => `exclude[]=${encodeURIComponent(id)}`).join('&');

  const response = await fetch(`${this.baseUrl}/api/users?${excludeParam}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
