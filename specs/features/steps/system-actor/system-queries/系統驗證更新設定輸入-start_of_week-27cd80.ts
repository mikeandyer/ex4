import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證更新設定輸入，start_of_week {int}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.validateUpdateSettingsInput as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({ int: param1 });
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
