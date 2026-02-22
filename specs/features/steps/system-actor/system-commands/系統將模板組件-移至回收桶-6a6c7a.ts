import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統將模板組件 {string} 移至回收桶',
  async function (this: CustomWorld) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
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
