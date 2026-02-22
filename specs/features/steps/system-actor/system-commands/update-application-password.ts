import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parseParamString } from '../helpers/parse-params';

/**
 * [事件風暴部位: System Command - UpdateApplicationPassword]
 * 參考 System-Command-Handler.md
 */
When(
  /^系統對用戶 "([^"]*)" 的應用程式密碼 "([^"]*)" 更新 name 為 "([^"]*)"，(.+)$/,
  async function (this: CustomWorld, userIdRef: string, uuid: string, name: string, paramStr: string) {
    const params = parseParamString(paramStr);
    const requesterIdRaw = params['requester_id'];
    const requesterId = requesterIdRaw === null || requesterIdRaw === '' ? null : (this.ids.get(requesterIdRaw) ?? requesterIdRaw);
    const requesterRole = params['requester_role'] ?? '';
    const userId = this.ids.get(userIdRef) ?? userIdRef;

    const service = this.services.updateApplicationPassword as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        requesterId,
        requesterRole,
        userId,
        uuid,
        name,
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

When(
  /^系統更新應用程式密碼，(.+)$/,
  async function (this: CustomWorld, paramStr: string) {
    const params = parseParamString(paramStr);
    const requesterIdRaw = params['requester_id'];
    const requesterId = requesterIdRaw === null || requesterIdRaw === '' ? null : (this.ids.get(requesterIdRaw) ?? requesterIdRaw);
    const requesterRole = params['requester_role'] ?? '';
    const userId = params['user_id'] === null || params['user_id'] === '' ? '' : (this.ids.get(params['user_id']!) ?? params['user_id']);
    const uuid = params['uuid'] ?? '';
    const name = params['name'] ?? '';

    const service = this.services.updateApplicationPassword as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({ requesterId, requesterRole, userId, uuid, name });
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') throw error;
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);

When(
  /^系統對用戶 "([^"]*)" 更新應用程式密碼，(.+)$/,
  async function (this: CustomWorld, userIdRef: string, paramStr: string) {
    const params = parseParamString(paramStr);
    const requesterIdRaw = params['requester_id'];
    const requesterId = requesterIdRaw === null || requesterIdRaw === '' ? null : (this.ids.get(requesterIdRaw) ?? requesterIdRaw);
    const requesterRole = params['requester_role'] ?? '';
    const userId = this.ids.get(userIdRef) ?? userIdRef;
    const uuid = params['uuid'] ?? '';
    const name = params['name'] ?? '';

    const service = this.services.updateApplicationPassword as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({ requesterId, requesterRole, userId, uuid, name });
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') throw error;
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);

When(
  /^系統對用戶 "([^"]*)" 的應用程式密碼 "([^"]*)" 更新 name 為空，(.+)$/,
  async function (this: CustomWorld, userIdRef: string, uuid: string, paramStr: string) {
    const params = parseParamString(paramStr);
    const requesterIdRaw = params['requester_id'];
    const requesterId = requesterIdRaw === null || requesterIdRaw === '' ? null : (this.ids.get(requesterIdRaw) ?? requesterIdRaw);
    const requesterRole = params['requester_role'] ?? '';
    const userId = this.ids.get(userIdRef) ?? userIdRef;

    const service = this.services.updateApplicationPassword as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({
        requesterId,
        requesterRole,
        userId,
        uuid,
        name: '',
      });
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
