import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統以 "([^"]+)" context 過濾文章 "([^"]+)" 的回應欄位(?:，(.*))?$/,
  async function (this: CustomWorld, context: string, postIdRef: string, paramsStr?: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = paramsStr ? parsePostParams(paramsStr) : {};

    const requesterId = params.requesterId != null ? (this.ids.get(String(params.requesterId)) ?? String(params.requesterId)) : null;
    const requesterRole = params.requesterRole != null ? String(params.requesterRole) : null;

    const service = this.services.filterResponseByContext as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        context,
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
