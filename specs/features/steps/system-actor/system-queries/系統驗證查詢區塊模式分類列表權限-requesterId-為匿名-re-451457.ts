import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證查詢區塊模式分類列表權限，requesterId 為匿名，requesterRole 為匿名',
  async function (this: CustomWorld) {
    const service = this.services.checkQueryBlockPatternCategoryListPermissions as { execute(cmd: unknown): Promise<unknown> };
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
