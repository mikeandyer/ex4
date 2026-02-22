import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的可見狀態不應包含 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const arr = (result['visibleStatus'] ?? result['visible_status'] ?? result['visibilities']) as unknown[];
    const val = Array.isArray(arr) ? arr : (typeof arr === 'string' ? [arr] : []);
    if (val.some((x: unknown) => String(x) === param1)) {
      throw new Error(`Expected visible status not to contain ${param1}`);
    }
});
