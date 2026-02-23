import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統更新導覽選單 {string} 的位置指派，locations [{string}, {string}]',
  async function (this: CustomWorld, menuIdRef: string, loc1: string, loc2: string) {
    const service = this.services.updateNavMenuLocations as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      menu_id: this.ids.get(menuIdRef) ?? menuIdRef,
      locations: [loc1, loc2],
    };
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
