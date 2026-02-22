import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對 GlobalStyles {string} 執行更新，styles color background {string}，settings color palette {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['GlobalStyles'] = param1;
    cmd['background'] = param2;
    cmd['palette'] = param3;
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
