import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果第 {int} 筆的 font_faces 應包含 {int} 筆字型面', async function (this: CustomWorld, param1: number, param2: number) {
    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(`No item at index ${param1}`);
    const arr = item['font_faces'];
    const len = Array.isArray(arr) ? arr.length : 0;
    if (len !== param2) {
      throw new Error(`Expected font_faces to have ${param2} items, got ${len}`);
    }
});
