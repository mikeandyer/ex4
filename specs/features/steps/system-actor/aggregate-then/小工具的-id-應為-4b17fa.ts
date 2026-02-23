import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 id 應為 {string}', async function (this: CustomWorld, expected: string) {
  const r = this.lastResult as { id?: string } | null;
  const widgetId = r?.id;
  if (!widgetId) throw new Error('No widget in lastResult');
  if (widgetId !== expected) {
    throw new Error(`Expected widget id to be "${expected}", got "${widgetId}"`);
  }
});
