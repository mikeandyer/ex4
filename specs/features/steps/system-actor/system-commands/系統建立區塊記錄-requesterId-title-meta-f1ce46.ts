import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立區塊記錄，requesterId {string}，title {string}，meta：',
  async function (this: CustomWorld, param1, param2, table) {
    const service = this.services.insertBlockRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['title'] = param2;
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
      if (result && typeof result === 'object' && 'id' in result) {
        this.ids.set('BLOCK-001', (result as { id: string }).id);
      }
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
