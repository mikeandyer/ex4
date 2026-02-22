import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('分頁結果應包含 {int} 個選單項目', async function (this: CustomWorld, param1: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const len = Array.isArray(items) ? items.length : 0;
    if (len !== param1) {
      throw new Error(`Expected ${param1} items, got ${len}`);
    }
});
