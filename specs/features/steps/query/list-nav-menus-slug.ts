import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/用戶 "(.+)" 查詢導覽選單列表，slug 為 (\[.+\])/, async function (this: CustomWorld, userName: string, slugJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const slugArr = JSON.parse(slugJson) as string[];

  const url = new URL(`${this.baseUrl}/api/nav-menus`);
  url.searchParams.set('slug', slugArr.join(','));

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
