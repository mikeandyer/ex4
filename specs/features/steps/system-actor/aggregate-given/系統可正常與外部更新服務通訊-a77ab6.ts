import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統可正常與外部更新服務通訊', async function (this: CustomWorld) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'dotorg_communication' },
    update: { status: 'GOOD', label: 'dotorg Communication: good', badgeColor: 'blue' },
    create: {
      test: 'dotorg_communication',
      status: 'GOOD',
      label: 'dotorg Communication: good',
      description: 'Communication with WordPress.org',
      badgeLabel: 'Security',
      badgeColor: 'blue',
      actions: '',
    },
  });
});
