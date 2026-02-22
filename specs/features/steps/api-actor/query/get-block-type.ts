import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢區塊類型 {string}', async function (this: CustomWorld, userName: string, blockTypeName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  // blockTypeName format: "namespace/name" e.g. "core/paragraph"
  const [namespace, name] = blockTypeName.split('/');
  const response = await fetch(`${this.baseUrl}/api/block-types/${namespace}/${name}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
