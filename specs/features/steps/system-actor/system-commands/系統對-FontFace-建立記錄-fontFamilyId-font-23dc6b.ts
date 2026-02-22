import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對 FontFace 建立記錄，fontFamilyId {string}，fontFaceSettings fontFamily {string} src {string} fontStyle {string} fontWeight {string}',
  async function (this: CustomWorld, param1, param2, param3, param4, param5) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['fontFamilyId'] = param1;
    cmd['fontFamily'] = param2;
    cmd['src'] = param3;
    cmd['fontStyle'] = param4;
    cmd['fontWeight'] = param5;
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
