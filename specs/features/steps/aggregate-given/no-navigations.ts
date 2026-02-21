import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中沒有任何導覽選單', async function (this: CustomWorld) {
  // 依賴 test isolation（每個 Scenario 前 DB 會被清空）
  // 不需要額外操作，確保不建立任何 WP_NAVIGATION 資料即可
});
