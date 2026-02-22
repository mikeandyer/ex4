import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的自動更新功能存在嚴重問題', async function (this: CustomWorld) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'background_updates' },
    update: { status: 'CRITICAL', label: 'Background Updates: critical', badgeColor: 'red' },
    create: {
      test: 'background_updates',
      status: 'CRITICAL',
      label: 'Background Updates: critical',
      description: 'Background updates test result',
      badgeLabel: 'Security',
      badgeColor: 'red',
      actions: '',
    },
  });
});
