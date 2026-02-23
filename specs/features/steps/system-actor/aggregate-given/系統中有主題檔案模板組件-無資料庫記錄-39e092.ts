import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案模板組件 {string}，無資料庫記錄', async function (this: CustomWorld, param1: string) {
  const [theme] = param1.includes('//') ? param1.split('//') : [param1, ''];
  await this.prisma.theme.upsert({
    where: { id: theme },
    update: {},
    create: {
      id: theme,
      name: theme,
      stylesheet: theme,
      template: theme,
      status: 'active',
      isBlockTheme: true,
    },
  });
});
