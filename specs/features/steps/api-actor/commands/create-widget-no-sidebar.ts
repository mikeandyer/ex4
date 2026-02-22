import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立小工具，id_base 為 {string} 但未提供 sidebar', async function (this: CustomWorld, actorName: string, idBase: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/widgets`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ id_base: idBase }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
