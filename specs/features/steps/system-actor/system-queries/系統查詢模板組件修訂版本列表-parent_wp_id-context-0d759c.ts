import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢模板組件修訂版本列表，parent_wp_id {int}，context {string}',
  async function (this: CustomWorld, param1: number, param2: string) {
    const service = this.services.queryTemplatePartRevisionList as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { parent_wp_id: param1, context: param2 };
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
