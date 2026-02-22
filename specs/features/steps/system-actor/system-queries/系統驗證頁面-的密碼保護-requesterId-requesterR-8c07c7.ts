import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證頁面 {string} 的密碼保護，requesterId {string}，requesterRole {string}',
  async function (this: CustomWorld, pageIdRef: string, requesterId: string, requesterRole: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const rid = this.ids.get(requesterId) ?? requesterId;
    const service = this.services.resolvePagePasswordProtection as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({
        pageId,
        requesterId: rid,
        requesterRole,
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
