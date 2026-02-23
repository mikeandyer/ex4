import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證上傳媒體輸入，file {string}，mimeType {string}，fileSize {int}',
  async function (this: CustomWorld, param1: string, param2: string, param3: number) {
    const service = this.services.validateUploadMediaInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['file'] = param1;
    cmd['mimeType'] = param2;
    cmd['fileSize'] = param3;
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
