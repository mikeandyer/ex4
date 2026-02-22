import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統執行區塊渲染，blockName {string}，attributes postsToShow {int}',
  async function (this: CustomWorld, param1, param2) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['blockName'] = param1;
    cmd['postsToShow'] = param2;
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
