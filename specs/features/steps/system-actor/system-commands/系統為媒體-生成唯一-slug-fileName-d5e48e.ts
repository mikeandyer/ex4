import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為媒體 {string} 生成唯一 slug，fileName {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.generateMediaUniqueSlug as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['mediaId'] = this.ids.get(String(param1)) ?? param1;
    cmd['fileName'] = param2;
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
