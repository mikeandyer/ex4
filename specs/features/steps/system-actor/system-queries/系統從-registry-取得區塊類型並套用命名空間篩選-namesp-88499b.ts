import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統從 registry 取得區塊類型並套用命名空間篩選，namespace {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.getBlockTypesFromRegistry as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['namespace'] = param1;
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
