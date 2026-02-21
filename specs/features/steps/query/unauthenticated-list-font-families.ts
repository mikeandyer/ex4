import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 未認證用戶查詢字型家族列表
 * @description 未認證用戶查詢字型家族列表（不帶 Authorization header）
 * @example
 *   When 未認證用戶查詢字型家族列表
 */
When('未認證用戶查詢字型家族列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/font-families`);
  this.lastResponse = response;
});
