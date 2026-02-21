import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端網址 {string} 回應包含：', async function (this: CustomWorld, url: string, table: DataTable) {
  const row = table.hashes()[0];
  await this.prisma.urlDetailsCache.upsert({
    where: { url },
    update: {
      title: row['title'] ?? '',
      icon: row['icon'] ?? '',
      description: row['description'] ?? '',
      image: row['image'] ?? '',
    },
    create: {
      url,
      title: row['title'] ?? '',
      icon: row['icon'] ?? '',
      description: row['description'] ?? '',
      image: row['image'] ?? '',
    },
  });
});
