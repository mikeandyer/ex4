import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  /^系統永久刪除頁面，pageId 未提供，requesterId "([^"]*)"，requesterRole "([^"]*)"$/,
  async function (this: CustomWorld, requesterId: string, requesterRole: string) {
    const rid = requesterId ? (this.ids.get(requesterId) ?? requesterId) : null;
    const service = this.services.forceDeletePage as { execute(cmd: unknown): Promise<unknown> };
    try {
      await service.execute({ pageId: undefined, requesterId: rid, requesterRole });
      this.lastResult = {};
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
