import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢字型集合列表
 * @description 未認證用戶嘗試查詢字型集合列表（不帶 Authorization header）
 * @example
 *   When 未認證用戶查詢字型集合列表
 */
When('未認證用戶查詢字型集合列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/font-collections`);
  this.lastResponse = response;
});
