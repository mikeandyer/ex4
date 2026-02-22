import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step Given 目前啟用的佈景主題為 {string}
 * @feature edit-site-export
 * @desc 在 options 表中設定目前啟用的佈景主題名稱（stylesheet），並確保 Theme 記錄存在
 */
Given('目前啟用的佈景主題為 {string}', async function (this: CustomWorld, themeName: string) {
  await this.prisma.option.upsert({
    where: { optionName: 'stylesheet' },
    update: { optionValue: themeName },
    create: { optionName: 'stylesheet', optionValue: themeName },
  });

  await this.prisma.option.upsert({
    where: { optionName: 'template' },
    update: { optionValue: themeName },
    create: { optionName: 'template', optionValue: themeName },
  });

  // 確保 Theme 記錄存在
  await this.prisma.theme.upsert({
    where: { stylesheet: themeName },
    update: { status: 'active' },
    create: {
      id: themeName,
      name: themeName,
      stylesheet: themeName,
      template: themeName,
      status: 'active',
      isBlockTheme: true,
    },
  });

  this.memo.set('activeTheme', themeName);
});
