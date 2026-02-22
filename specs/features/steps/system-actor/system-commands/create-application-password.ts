import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parseParamString } from '../helpers/parse-params';

/**
 * [事件風暴部位: System Command - CreateApplicationPassword]
 * 參考 System-Command-Handler.md
 */
When(
  /^系統對用戶 "([^"]*)" 建立應用程式密碼，(.+)$/,
  async function (this: CustomWorld, userIdRef: string, paramStr: string) {
    const params = parseParamString(paramStr);
    const requesterIdRaw = params['requester_id'];
    const requesterId = requesterIdRaw === null || requesterIdRaw === '' ? null : (this.ids.get(requesterIdRaw) ?? requesterIdRaw);
    const requesterRole = params['requester_role'] ?? '';
    const userId = this.ids.get(userIdRef) ?? userIdRef;
    const name = params['name'] ?? '';
    const appId = params['app_id'] ?? undefined;

    const service = this.services.createApplicationPassword as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        requesterId,
        requesterRole,
        userId,
        name,
        appId: appId ?? null,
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
