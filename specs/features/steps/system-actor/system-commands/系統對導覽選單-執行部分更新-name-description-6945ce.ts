import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對導覽選單 {string} 執行部分更新，name {string}，description {string}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['name'] = param1;
    cmd['description'] = param2;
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
