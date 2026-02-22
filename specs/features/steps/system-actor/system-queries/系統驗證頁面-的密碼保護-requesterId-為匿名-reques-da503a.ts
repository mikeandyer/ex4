import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證頁面 {string} 的密碼保護，requesterId 為匿名，requesterRole 為匿名',
  async function (this: CustomWorld, pageIdRef: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const service = this.services.resolvePagePasswordProtection as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({
        pageId,
        requesterId: null,
        requesterRole: null,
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
