import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的自動更新功能正常運作', async function (this: CustomWorld) {
  await this.prisma.siteHealthTest.upsert({
    where: { test: 'background_updates' },
    update: { status: 'GOOD', label: 'Background Updates: good', badgeColor: 'blue' },
    create: {
      test: 'background_updates',
      status: 'GOOD',
      label: 'Background Updates: good',
      description: 'Background updates test result',
      badgeLabel: 'Security',
      badgeColor: 'blue',
      actions: '',
    },
  });
});
