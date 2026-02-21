import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得背景更新測試結果', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/site-health/tests/background-updates`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
