import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 id 應符合格式 {string}', async function (this: CustomWorld, pattern: string) {
  const r = this.lastResult as { id?: string } | null;
  const widgetId = r?.id;
  if (!widgetId) throw new Error('No widget in lastResult');
  const regex = new RegExp('^' + pattern.replace(/\{number\}/g, '\\d+') + '$');
  if (!regex.test(widgetId)) {
    throw new Error(`Expected widget id to match "${pattern}", got "${widgetId}"`);
  }
});
