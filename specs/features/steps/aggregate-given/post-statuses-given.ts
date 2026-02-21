import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下文章狀態：', function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  this.memo.set('post_statuses', rows);
  // Post statuses are code-registered (程式碼註冊), not stored in DB.
  // This step stores expected test data in memo for scenario reference.
});
