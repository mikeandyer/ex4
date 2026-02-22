import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立導航記錄，title {string}，content {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.insertNavigationRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['title'] = param1;
    cmd['content'] = param2;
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
