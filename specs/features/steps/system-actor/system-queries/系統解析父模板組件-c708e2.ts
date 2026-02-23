import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析父模板組件 {string}',
  async function (this: CustomWorld, parentTemplatePartId: string) {
    const service = this.services.resolveParentTemplatePart as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { parent_template_part_id: parentTemplatePartId };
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
