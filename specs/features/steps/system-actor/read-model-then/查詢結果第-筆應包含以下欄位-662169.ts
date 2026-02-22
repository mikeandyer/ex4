import { Then, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆應包含以下欄位：', async function (this: CustomWorld, param1: number, table: DataTable) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const rows = table.rows();
    for (const row of rows) {
      const field = row[0];
      if (!(field in item) || item[field] === undefined) {
        throw new Error(`Expected field ${field} to exist`);
      }
    }
});
