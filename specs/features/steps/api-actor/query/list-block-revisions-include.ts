import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 查詢區塊 "([^"]+)" 的修訂版本列表，include 為 (\[.+\])$/, async function (this: CustomWorld, userName: string, blockId: string, includeIds: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(blockId) ?? blockId;

  // 解析 JSON array string，將每個 ID 透過 this.ids 轉換為資料庫 ID
  const idArray = JSON.parse(includeIds) as string[];
  const dbIds = idArray.map(id => this.ids.get(id) ?? id);

  const response = await fetch(`${this.baseUrl}/api/blocks/${parentDbId}/revisions?include=${dbIds.join(',')}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
