import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統驗證更新文章 "([^"]+)" 的權限，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const requesterIdRaw = params.requesterId ?? params.requester_id;
    const requesterId = requesterIdRaw != null ? (this.ids.get(String(requesterIdRaw)) ?? String(requesterIdRaw)) : null;
    const requesterRole = (params.requesterRole ?? params.requester_role) != null ? String(params.requesterRole ?? params.requester_role) : '';
    const requestedStatus = params.requestedStatus != null ? String(params.requestedStatus) : undefined;
    const requestedAuthorId = params.requestedAuthorId != null ? (this.ids.get(String(params.requestedAuthorId)) ?? String(params.requestedAuthorId)) : undefined;
    const requestedSticky = params.requestedSticky === true;

    const service = this.services.checkUpdatePermissions as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        requesterId,
        requesterRole,
        requestedStatus,
        requestedAuthorId,
        requestedSticky,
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
