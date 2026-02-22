import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統解析文章列表可見狀態，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    const requesterIdRaw = params.requesterId ?? params.requester_id;
    const requesterId = requesterIdRaw != null ? (this.ids.get(String(requesterIdRaw)) ?? String(requesterIdRaw)) : null;
    const requesterRole = (params.requesterRole ?? params.requester_role) != null ? String(params.requesterRole ?? params.requester_role) : null;
    const context = params.context != null ? String(params.context) : undefined;
    const requestedStatus = params.requestedStatus != null ? String(params.requestedStatus) : undefined;

    const service = this.services.resolveListVisibility as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        requesterId,
        requesterRole,
        context,
        requestedStatus,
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
