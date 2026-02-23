import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案範本 {string}', async function (this: CustomWorld, param1: string) {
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
  const opt = await this.prisma.option.findUnique({ where: { optionName: 'theme_templates' } });
  const list: string[] = opt?.optionValue ? (JSON.parse(opt.optionValue) as string[]) : [];
  if (!list.includes(param1)) list.push(param1);
  await this.prisma.option.upsert({
    where: { optionName: 'theme_templates' },
    update: { optionValue: JSON.stringify(list) },
    create: { optionName: 'theme_templates', optionValue: JSON.stringify(list) },
  });
});
