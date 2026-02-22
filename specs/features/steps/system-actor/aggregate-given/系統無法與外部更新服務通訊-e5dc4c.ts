import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統無法與外部更新服務通訊', async function (this: CustomWorld) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'dotorg_communication' },
    update: { status: 'CRITICAL', label: 'dotorg Communication: critical', badgeColor: 'red' },
    create: {
      test: 'dotorg_communication',
      status: 'CRITICAL',
      label: 'dotorg Communication: critical',
      description: 'Communication with WordPress.org failed',
      badgeLabel: 'Security',
      badgeColor: 'red',
      actions: '',
    },
  });
});
