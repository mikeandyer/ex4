import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析範本 {string}',
  async function (this: CustomWorld, templateId: string) {
    const service = this.services.resolveTemplate as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { template_id: templateId };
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
