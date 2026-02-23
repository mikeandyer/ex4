import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對小工具 {string} 執行更新，sidebar {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.updateWidget as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['widgetId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : param1;
    cmd['sidebar'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : param2;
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
