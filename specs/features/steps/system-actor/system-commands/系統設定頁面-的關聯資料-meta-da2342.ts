import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統設定頁面 {string} 的關聯資料，meta:',
  async function (this: CustomWorld, param1: string, table: import('@cucumber/cucumber').DataTable) {
    const service = this.services.setPageRelatedData as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['pageId'] = this.ids.get(param1) ?? param1;
    cmd['table'] = table;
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
