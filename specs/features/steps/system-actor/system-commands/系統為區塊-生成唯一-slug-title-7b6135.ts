import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為區塊 {string} 生成唯一 slug，title {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.generateBlockUniqueSlug as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['blockId'] = this.ids.get(String(param1)) ?? param1;
    cmd['title'] = param2;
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
