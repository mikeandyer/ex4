import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得全域樣式 {string} 的修訂版本 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, gsId: string, revisionId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const gsDbId = this.ids.get(gsId) ?? gsId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/global-styles/${gsDbId}/revisions/${revDbId}?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
