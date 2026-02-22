import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 查詢導覽選單列表，include 為 (\[.+\])/, async function (this: CustomWorld, userName: string, includeJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const includeArr = JSON.parse(includeJson) as string[];
  const resolvedIds = includeArr.map(id => this.ids.get(id) ?? id).join(',');

  const url = new URL(`${this.baseUrl}/api/nav-menus`);
  url.searchParams.set('include', resolvedIds);

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
