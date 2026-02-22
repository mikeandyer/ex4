import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對側邊欄 {string} 更新 widgets，widgets [{string},{string},{string}]',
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
