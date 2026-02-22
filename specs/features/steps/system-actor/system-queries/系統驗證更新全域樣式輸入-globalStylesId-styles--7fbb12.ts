import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證更新全域樣式輸入，globalStylesId {string}，styles color background {string}，settings color palette {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.validateUpdateGlobalStylesInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['globalStylesId'] = param1;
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
