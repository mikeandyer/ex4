import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證查詢範本修訂版本列表權限，requester_id 為匿名，requester_role 為匿名',
  async function (this: CustomWorld) {
    const service = this.services.checkQueryTemplateRevisionListPermissions as { execute(cmd: unknown): Promise<unknown> };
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
