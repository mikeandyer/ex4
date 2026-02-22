import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立分類記錄，name {string}，meta：',
  async function (this: CustomWorld, param1, table) {
    const service = this.services.insertCategoryRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['name'] = param1;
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
