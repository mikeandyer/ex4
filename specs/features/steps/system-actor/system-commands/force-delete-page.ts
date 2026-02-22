import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  /^系統永久刪除頁面 "([^"]+)"，requesterId (?:為匿名|"([^"]*)")，requesterRole (?:為匿名|"([^"]*)")$/,
  async function (this: CustomWorld, pageIdRef: string, requesterId?: string, requesterRole?: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const rid = requesterId ? (this.ids.get(requesterId) ?? requesterId) : null;
    const rrole = requesterRole ?? '';

    const service = this.services.forceDeletePage as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({ pageId, requesterId: rid, requesterRole: rrole });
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
