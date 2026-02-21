import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('全域樣式 {string} 的 settings 包含：', async function (this: CustomWorld, gsId: string, table: DataTable) {
  const dbId = this.ids.get(gsId);
  if (!dbId) throw new Error(`找不到全域樣式 '${gsId}' 的 ID，請先建立全域樣式`);

  const rows = table.hashes();
  const settingsObj: Record<string, string> = {};
  for (const row of rows) {
    Object.assign(settingsObj, row);
  }

  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: dbId, metaKey: '_wp_global_styles_settings' } },
    update: { metaValue: JSON.stringify(settingsObj) },
    create: { postId: dbId, metaKey: '_wp_global_styles_settings', metaValue: JSON.stringify(settingsObj) },
  });
});
