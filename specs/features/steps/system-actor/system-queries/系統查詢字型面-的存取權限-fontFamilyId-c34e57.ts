import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢字型面 {string} 的存取權限，fontFamilyId {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.queryFontFace as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['fontFaceId'] = this.ids.get(param1) ?? param1;
    cmd['fontFamilyId'] = this.ids.get(param2) ?? param2;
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
