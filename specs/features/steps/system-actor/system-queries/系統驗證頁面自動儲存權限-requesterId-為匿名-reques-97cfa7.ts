import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證頁面自動儲存權限，requesterId 為匿名，requesterRole {string}，parentId {string}',
  async function (this: CustomWorld, requesterRole: string, parentId: string) {
    const parentIdResolved = this.ids.get(parentId) ?? parentId;
    const service = this.services.checkPageAutosavePermissions as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({
        requesterId: null,
        requesterRole,
        parentId: parentIdResolved,
      });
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
