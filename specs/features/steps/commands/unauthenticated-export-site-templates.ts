import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 未認證用戶匯出區塊模板
 * @feature edit-site-export
 * @api POST /api/edit-site/export
 */
When('未認證用戶匯出區塊模板', async function (this: CustomWorld) {
  // TODO: 發送未認證的匯出請求
  const response = await fetch(`${this.baseUrl}/api/edit-site/export`, {
    method: 'POST',
  });

  this.lastResponse = response;
});
