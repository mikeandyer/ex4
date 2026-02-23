import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為導覽選單 {string} 指派位置，locations [{string}, {string}]',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.assignNavMenuLocations as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['menuId'] = this.ids.get(String(param1)) ?? param1;
    cmd['locations'] = [param2, param3];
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
