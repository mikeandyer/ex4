import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證網址輸入，url 未提供',
  async function (this: CustomWorld) {
    const service = this.services.validateUrlInput as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({  });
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
