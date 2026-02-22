import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢模板組件修訂版本列表，parent_wp_id {int}，per_page {int}，page {int}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.queryTemplatePartRevisionList as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['int'] = param1;
    cmd['int'] = param2;
    cmd['int'] = param3;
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
