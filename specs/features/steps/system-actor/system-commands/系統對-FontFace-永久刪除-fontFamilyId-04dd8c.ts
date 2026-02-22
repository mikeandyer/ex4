import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對 FontFace {string} 永久刪除，fontFamilyId {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['FontFace'] = param1;
    cmd['fontFamilyId'] = param2;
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
