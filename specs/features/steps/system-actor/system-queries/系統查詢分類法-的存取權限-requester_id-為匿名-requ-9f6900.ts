import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢分類法 {string} 的存取權限，requester_id 為匿名，requester_role 為匿名，context {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.queryTaxonomy as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['slug'] = param1;
    cmd['requesterId'] = null;
    cmd['requesterRole'] = null;
    cmd['context'] = param2 ?? 'view';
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
