import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統更新頁面 {string} 的關聯資料，meta:',
  async function (this: CustomWorld, pageIdRef: string, table: DataTable) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const meta: Record<string, string> = {};
    for (const row of table.hashes()) {
      const key = row['key'] ?? row['meta_key'];
      const value = row['value'] ?? row['meta_value'];
      if (key) meta[key] = value ?? '';
    }

    const service = this.services.updatePageAssociations as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({ pageId, meta });
      this.lastResult = {};
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
