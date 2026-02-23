import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部佈景模式目錄有以下模式：', async function (this: CustomWorld, table: DataTable) {
  const patterns = table.hashes().map((row, i) => ({
    ...row,
    key: row['key'] ?? `PAT-${String(i + 1).padStart(3, '0')}`,
  }));
  this.memo.set('patternDirectory', patterns);
  this.memo.set('patterns', patterns);
});
