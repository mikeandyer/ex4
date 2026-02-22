import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的資料庫 ID 應為 {int}', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['databaseId'] ?? result['database_id'] ?? result['id'];
    if (Number(actual) !== param1) {
      throw new Error(`Expected database ID to be ${param1}, got ${actual}`);
    }
});
