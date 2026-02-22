import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對 FontFamily {string} 執行部分更新，fontFamilySettings fontFamily {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['FontFamily'] = param1;
    cmd['fontFamily'] = param2;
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
