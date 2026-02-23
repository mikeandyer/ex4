import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統更新區塊 {string} 的中繼資料，meta：',
  async function (this: CustomWorld, param1: string, table: DataTable) {
    const service = this.services.updateBlock as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['blockId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    const meta: Record<string, string> = {};
    for (const row of table.hashes()) {
      const k = (row as Record<string, string>).key ?? (row as Record<string, string>).meta_key;
      const v = (row as Record<string, string>).value ?? (row as Record<string, string>).meta_value;
      if (k) meta[k] = v ?? '';
    }
    cmd['meta'] = meta;
    try {
      const result = await service.execute(cmd);
      this.lastResult = result;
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
