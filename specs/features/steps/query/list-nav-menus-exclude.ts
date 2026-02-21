import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 查詢導覽選單列表，exclude 為 (\[.+\])/, async function (this: CustomWorld, userName: string, excludeJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const excludeArr = JSON.parse(excludeJson) as string[];
  const resolvedIds = excludeArr.map(id => this.ids.get(id) ?? id).join(',');

  const url = new URL(`${this.baseUrl}/api/nav-menus`);
  url.searchParams.set('exclude', resolvedIds);

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
