import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（依 parent ID 篩選）
When('未認證用戶查詢分類列表，parent 為 {string}', async function (this: CustomWorld, parentId: string) {
  const resolvedId = this.ids.get(parentId) ?? parentId;
  const params = new URLSearchParams({ parent: resolvedId });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
