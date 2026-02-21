import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統不允許匿名留言', async function (this: CustomWorld) {
  await this.prisma.option.upsert({
    where: { optionName: 'allow_anonymous_comments' },
    update: { optionValue: 'false' },
    create: { optionName: 'allow_anonymous_comments', optionValue: 'false', autoload: true },
  });
});
