import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  /^系統查詢文章 "([^"]+)" 的存取權限，requesterId (?:為匿名|"([^"]*)")，requesterRole (?:為匿名|"([^"]*)")$/,
  async function (this: CustomWorld, postIdRef: string, requesterId?: string, requesterRole?: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const rid = requesterId ? (this.ids.get(requesterId) ?? requesterId) : null;
    const rrole = requesterRole ?? '';

    const service = this.services.resolvePostAccess as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({ postId, requesterId: rid, requesterRole: rrole });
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
