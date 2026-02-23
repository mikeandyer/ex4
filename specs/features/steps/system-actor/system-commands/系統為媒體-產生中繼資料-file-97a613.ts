import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為媒體 {string} 產生中繼資料，file {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.generateMediaMetadata as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['mediaId'] = this.ids.get(String(param1)) ?? param1;
    cmd['file'] = param2;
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
