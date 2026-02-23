import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢字型集合列表，requesterId {string}，requesterRole {string}，page {int}，per_page {int}',
  async function (this: CustomWorld, param1: string, param2: string, param3: number, param4: number) {
    const service = this.services.queryFontCollectionList as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['page'] = param3;
    cmd['per_page'] = param4;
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
