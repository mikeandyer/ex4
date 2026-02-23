import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為分類 {string} 生成唯一 slug，name {string}，slug {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.generateCategoryUniqueSlug as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['categoryId'] = this.ids.get(String(param1)) ?? param1;
    cmd['name'] = param2;
    cmd['slug'] = param3;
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
