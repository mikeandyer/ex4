import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端網址 {string} 無法存取', async function (this: CustomWorld, url: string) {
  // Ensure no cache entry exists for this URL (simulates unreachable)
  await this.prisma.urlDetailsCache.deleteMany({ where: { url } });
});
