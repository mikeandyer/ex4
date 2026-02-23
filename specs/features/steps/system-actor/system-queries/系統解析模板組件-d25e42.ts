import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析模板組件 {string}',
  async function (this: CustomWorld, templatePartId: string) {
    const service = this.services.resolveTemplatePart as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { template_part_id: templatePartId };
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
