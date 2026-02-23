import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案模板組件 {string}，area {string}', async function (this: CustomWorld, param1: string, param2: string) {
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
  const opt = await this.prisma.option.findUnique({ where: { optionName: 'theme_template_parts' } });
  const list: { id: string; area: string }[] = opt?.optionValue ? (JSON.parse(opt.optionValue) as { id: string; area: string }[]) : [];
  const existing = list.find((x) => x.id === param1);
  if (!existing) list.push({ id: param1, area: param2 });
  else existing.area = param2;
  await this.prisma.option.upsert({
    where: { optionName: 'theme_template_parts' },
    update: { optionValue: JSON.stringify(list) },
    create: { optionName: 'theme_template_parts', optionValue: JSON.stringify(list) },
  });
});
