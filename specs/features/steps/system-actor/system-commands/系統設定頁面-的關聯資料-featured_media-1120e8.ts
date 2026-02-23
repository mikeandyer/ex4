import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統設定頁面 {string} 的關聯資料，featured_media {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.setPageRelatedData as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['pageId'] = this.ids.get(param1) ?? param1;
    cmd['featured_media'] = this.ids.get(param2) ?? param2;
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
