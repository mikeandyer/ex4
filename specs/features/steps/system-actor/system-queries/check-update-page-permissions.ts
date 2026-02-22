import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parseParamString } from '../helpers/parse-params';

When(
  /^系統驗證頁面 "([^"]+)" 的更新權限，(.*)$/,
  async function (this: CustomWorld, pageIdRef: string, paramsStr: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const params = parseParamString(paramsStr);
    const requesterId = params.requester_id ?? params.requesterId;
    const requesterRole = params.requester_role ?? params.requesterRole ?? '';

    const rid = requesterId ? (this.ids.get(requesterId) ?? requesterId) : null;

    const service = this.services.checkUpdatePagePermissions as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({ pageId, requesterId: rid, requesterRole });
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
