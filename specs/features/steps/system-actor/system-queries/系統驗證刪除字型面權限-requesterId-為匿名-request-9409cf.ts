import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證刪除字型面權限，requesterId 為匿名，requesterRole {string}，fontFamilyId {string}，fontFaceId {string}，force true',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.checkDeleteFontFacePermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterRole'] = param1;
    cmd['fontFamilyId'] = param2;
    cmd['fontFaceId'] = param3;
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
