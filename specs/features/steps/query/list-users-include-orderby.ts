import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 查詢用戶列表，include 為 (\[.+\])，排序為 "include"$/, async function (this: CustomWorld, userName: string, includeJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const ids = JSON.parse(includeJson) as string[];
  const resolvedIds = ids.map(id => this.ids.get(id) ?? id);
  const includeParam = resolvedIds.map(id => `include[]=${encodeURIComponent(id)}`).join('&');

  const response = await fetch(`${this.baseUrl}/api/users?${includeParam}&orderby=include`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
