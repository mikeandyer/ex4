import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then(
  '查詢結果的第 {int} 筆應為 {string}',
  async function (this: CustomWorld, index: number, expectedIdRef: string) {
    const result = this.lastResult as { items?: Array<{ id?: string; slug?: string }> } | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const items = Array.isArray(result) ? result : result.items ?? [];
    const item = items[index - 1];
    if (!item) throw new Error(`No item at index ${index}`);
    const expectedId = this.ids.get(expectedIdRef) ?? expectedIdRef;
    const actualId = item.id ?? item.slug ?? '';
    if (actualId !== expectedId) {
      throw new Error(`Expected item at index ${index} to be ${expectedIdRef} (${expectedId}), got ${actualId}`);
    }
  },
);
