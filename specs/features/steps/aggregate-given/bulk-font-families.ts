import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step Given 系統中有 {int} 個字型家族
 * @description 批量建立指定數量的字型家族記錄
 * @example
 *   Given 系統中有 15 個字型家族
 */
Given('系統中有 {int} 個字型家族', async function (this: CustomWorld, count: number) {
  for (let i = 0; i < count; i++) {
    const name = `Font ${i + 1}`;
    const slug = `font-${i + 1}`;
    const fontFamily = `'Font ${i + 1}', sans-serif`;
    const ff = await this.prisma.fontFamily.upsert({
      where: { slug },
      update: {},
      create: {
        name,
        slug,
        fontFamily,
      },
    });
    this.ids.set(name, ff.id);
    this.ids.set(slug, ff.id);
  }
});
