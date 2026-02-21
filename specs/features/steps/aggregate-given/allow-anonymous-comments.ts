import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統允許匿名留言', async function (this: CustomWorld) {
  await this.prisma.option.upsert({
    where: { optionName: 'allow_anonymous_comments' },
    update: { optionValue: 'true' },
    create: { optionName: 'allow_anonymous_comments', optionValue: 'true', autoload: true },
  });
});
