import { When } from '@cucumber/cucumber';
import type { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統計算各目錄磁碟使用量',
  async function (this: CustomWorld) {
    const service = this.services.calculateDirectorySizes as { execute(cmd: unknown): Promise<unknown> };
    const table = this.memo.get('directorySizesTable') as DataTable | undefined;
    const directorySizes = table ? table.hashes() : undefined;
    const cmd: Record<string, unknown> = directorySizes ? { directorySizes } : {};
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
