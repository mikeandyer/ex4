import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統驗證文章 "([^"]+)" 的密碼保護，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const providedPassword = params.providedPassword != null ? String(params.providedPassword) : null;
    const requesterId = params.requesterId != null ? (this.ids.get(String(params.requesterId)) ?? String(params.requesterId)) : undefined;
    const requesterRole = params.requesterRole != null ? String(params.requesterRole) : undefined;

    const service = this.services.resolvePasswordProtection as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        providedPassword,
        requesterId,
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
