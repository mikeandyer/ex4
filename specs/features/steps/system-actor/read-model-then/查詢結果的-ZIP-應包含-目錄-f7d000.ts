import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 ZIP 應包含 {string} 目錄', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const zipBuf = result['ZIP'] as Buffer | Uint8Array | undefined;
    if (!zipBuf) throw new Error('No ZIP in result');
    const buf = Buffer.isBuffer(zipBuf) ? zipBuf : Buffer.from(zipBuf);
    if (!buf.includes(Buffer.from(param1, 'utf8'))) {
      throw new Error(`Expected ZIP to contain directory ${param1}`);
    }
});
