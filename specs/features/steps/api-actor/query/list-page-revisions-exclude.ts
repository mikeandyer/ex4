import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢頁面 {string} 的修訂版本列表，exclude 為 {string}', async function (this: CustomWorld, userName: string, pageId: string, excludeIds: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(pageId) ?? pageId;

  const idArray = JSON.parse(excludeIds) as string[];
  const dbIds = idArray.map(function (id) { return this.ids.get(id) ?? id; }, this);

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/revisions?exclude=${dbIds.join(',')}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});

When(/^用戶 "([^"]+)" 查詢頁面 "([^"]+)" 的修訂版本列表，exclude 為 (\[.+\])$/, async function (this: CustomWorld, userName: string, pageId: string, excludeJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const parentDbId = this.ids.get(pageId) ?? pageId;
  const idArray = JSON.parse(excludeJson) as string[];
  const dbIds = idArray.map((id: string) => this.ids.get(id) ?? id);
  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/revisions?exclude=${dbIds.join(',')}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
