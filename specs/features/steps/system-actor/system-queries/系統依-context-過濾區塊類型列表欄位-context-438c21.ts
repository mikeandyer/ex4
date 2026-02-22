import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統依 context 過濾區塊類型列表欄位，context ',
  async function (this: CustomWorld) {
    const service = this.services.filterByContext as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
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
