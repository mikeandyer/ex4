import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對留言 {string} 執行部分更新，meta：',
  async function (this: CustomWorld, commentIdRef: string, table: DataTable) {
    const service = this.services.patchComment as { execute(cmd: unknown): Promise<unknown> };
    const rows = table.hashes();
    const meta: Record<string, string> = {};
    for (const row of rows) {
      meta[row['key']] = row['value'];
    }
    const cmd: Record<string, unknown> = {
      comment_id: this.ids.get(commentIdRef) ?? commentIdRef,
      meta,
    };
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
