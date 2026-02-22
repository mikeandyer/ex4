import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的背景更新測試狀態為 {string}', async function (this: CustomWorld, status: string) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'background_updates' },
    update: { status: status.toUpperCase() as 'GOOD' | 'RECOMMENDED' | 'CRITICAL', testedAt: new Date() },
    create: {
      test: 'background_updates',
      status: status.toUpperCase() as 'GOOD' | 'RECOMMENDED' | 'CRITICAL',
      label: `Background Updates: ${status}`,
      description: 'Background updates test result',
      badgeLabel: 'Security',
      badgeColor: status === 'good' ? 'blue' : 'red',
      actions: '',
    },
  });
});

Given('系統的 dotorg 通訊測試狀態為 {string}', async function (this: CustomWorld, status: string) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'dotorg_communication' },
    update: { status: status.toUpperCase() as 'GOOD' | 'RECOMMENDED' | 'CRITICAL', testedAt: new Date() },
    create: {
      test: 'dotorg_communication',
      status: status.toUpperCase() as 'GOOD' | 'RECOMMENDED' | 'CRITICAL',
      label: `dotorg Communication: ${status}`,
      description: 'Communication with WordPress.org test result',
      badgeLabel: 'Security',
      badgeColor: status === 'good' ? 'blue' : 'red',
      actions: '',
    },
  });
});
