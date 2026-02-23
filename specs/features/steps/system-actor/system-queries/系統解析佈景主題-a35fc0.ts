import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析佈景主題 {string}',
  async function (this: CustomWorld, stylesheet: string) {
    const service = this.services.resolveTheme as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { stylesheet };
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
