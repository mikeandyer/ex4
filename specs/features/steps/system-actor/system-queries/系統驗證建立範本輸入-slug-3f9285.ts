import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證建立範本輸入，slug {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.validateCreateTemplateInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['slug'] = param1;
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
