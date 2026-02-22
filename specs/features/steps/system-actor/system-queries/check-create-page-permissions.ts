import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parseParamString } from '../helpers/parse-params';

When(
  /^系統驗證建立頁面權限，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parseParamString(paramsStr);
    const requesterId = params.requester_id ?? params.requesterId;
    const requesterRole = params.requester_role ?? params.requesterRole ?? '';

    const rid = requesterId ? (this.ids.get(requesterId) ?? requesterId) : null;

    const service = this.services.checkCreatePagePermissions as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({ requesterId: rid, requesterRole });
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
