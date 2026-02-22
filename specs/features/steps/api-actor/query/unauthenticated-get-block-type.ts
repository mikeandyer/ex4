import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢區塊類型 {string}', async function (this: CustomWorld, blockTypeName: string) {
  const [namespace, name] = blockTypeName.split('/');
  const response = await fetch(`${this.baseUrl}/api/block-types/${namespace}/${name}`);

  this.lastResponse = response;
});
