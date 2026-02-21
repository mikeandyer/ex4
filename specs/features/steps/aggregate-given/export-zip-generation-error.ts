import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step Given 匯出 ZIP 生成過程發生錯誤
 * @feature edit-site-export
 * @desc 設定一個標記，讓匯出 ZIP 生成過程模擬失敗
 *       實作時可透過 memo 傳遞旗標，由 API handler 判斷是否模擬錯誤
 */
Given('匯出 ZIP 生成過程發生錯誤', async function (this: CustomWorld) {
  this.memo.set('simulateExportZipError', true);
  // Also store in options table so the API can read it
  await this.prisma.option.upsert({
    where: { optionName: '_test_simulate_export_error' },
    update: { optionValue: 'true' },
    create: { optionName: '_test_simulate_export_error', optionValue: 'true', autoload: false },
  });
});
