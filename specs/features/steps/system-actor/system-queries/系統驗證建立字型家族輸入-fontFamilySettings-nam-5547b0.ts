import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證建立字型家族輸入，fontFamilySettings name {string} slug {string} fontFamily {string}，themeJsonVersion {int}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number) {
    const service = this.services.validateCreateFontFamilyInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['name'] = param1;
    cmd['slug'] = param2;
    cmd['fontFamily'] = param3;
    cmd['themeJsonVersion'] = param4;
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
