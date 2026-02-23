import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對範本 {string} 執行更新，description {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.updateTemplate as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['templateId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['description'] = param2;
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
