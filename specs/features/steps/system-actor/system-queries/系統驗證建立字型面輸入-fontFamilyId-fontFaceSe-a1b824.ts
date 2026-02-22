import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證建立字型面輸入，fontFamilyId {string}，fontFaceSettings fontFamily {string} src {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.validateCreateFontFaceInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['fontFamilyId'] = param1;
    cmd['fontFamily'] = param2;
    cmd['src'] = param3;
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
