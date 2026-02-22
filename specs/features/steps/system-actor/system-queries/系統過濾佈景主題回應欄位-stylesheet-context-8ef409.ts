import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統過濾佈景主題回應欄位，stylesheet {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.filterThemeResponseFields as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['stylesheet'] = param1;
    cmd['context'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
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
