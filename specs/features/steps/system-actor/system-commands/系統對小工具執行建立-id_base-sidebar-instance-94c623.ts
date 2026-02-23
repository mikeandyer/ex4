import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對小工具執行建立，id_base {string}，sidebar {string}，instance title {string} content {string}',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.createWidget as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['id_base'] = param1;
    cmd['sidebar'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : param2;
    cmd['title'] = param3;
    cmd['content'] = param4;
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
