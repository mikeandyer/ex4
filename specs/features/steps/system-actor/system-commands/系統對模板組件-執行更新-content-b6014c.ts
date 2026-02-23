import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對模板組件 {string} 執行更新，content {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.updateTemplatePart as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['templatePartId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['content'] = param2;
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
