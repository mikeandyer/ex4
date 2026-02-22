import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的資料庫 ID 應為空', async function (this: CustomWorld, ) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['databaseId'] ?? result['database_id'] ?? result['id'];
    if (actual !== null && actual !== undefined && actual !== '') {
      throw new Error(`Expected database ID to be empty, got ${actual}`);
    }
});
