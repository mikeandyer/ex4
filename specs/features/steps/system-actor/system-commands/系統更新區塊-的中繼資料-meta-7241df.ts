import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統更新區塊 {string} 的中繼資料，meta：',
  async function (this: CustomWorld, table) {
    const service = this.services.updateBlock as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['table'] = table;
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
