import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的自動更新功能存在可改善項目', async function (this: CustomWorld) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'background_updates' },
    update: { status: 'RECOMMENDED', label: 'Background Updates: recommended', badgeColor: 'orange' },
    create: {
      test: 'background_updates',
      status: 'RECOMMENDED',
      label: 'Background Updates: recommended',
      description: 'Background updates test result',
      badgeLabel: 'Security',
      badgeColor: 'orange',
      actions: '',
    },
  });
});
