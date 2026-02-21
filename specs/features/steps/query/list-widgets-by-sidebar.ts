import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢小工具列表，篩選側邊欄為 {string}', async function (this: CustomWorld, actorName: string, sidebar: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/widgets?sidebar=${encodeURIComponent(sidebar)}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
