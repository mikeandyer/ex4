import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證更新模板組件權限，requester_id 為匿名，requester_role 為匿名',
  async function (this: CustomWorld) {
    const service = this.services.checkUpdateTemplatePartPermissions as { execute(cmd: unknown): Promise<unknown> };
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
