import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統依 context {string} 過濾用戶 {string} 的回應欄位',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.filterByContext as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['context'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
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
