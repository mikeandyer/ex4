import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析導航列表可見範圍，requesterId {string}，requesterRole {string}，requestedStatus {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.resolveNavigationListVisibility as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['requestedStatus'] = param3;
    try {
      const result = await service.execute(cmd);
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
