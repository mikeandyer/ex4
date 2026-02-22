import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端網址 {string} 回應正常', async function (this: CustomWorld, url: string) {
  await this.prisma.urlDetailsCache.upsert({
    where: { url },
    update: { title: url, icon: '', description: '', image: '' },
    create: { url, title: url, icon: '', description: '', image: '' },
  });
});
