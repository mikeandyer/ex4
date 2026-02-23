import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('查詢結果的 badge 應包含欄位 {string}', async function (this: CustomWorld, fieldName: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const badge = result['badge'];
  if (!badge || typeof badge !== 'object') {
    throw new Error(`Expected badge to be an object, got ${badge}`);
  }
  if (!(fieldName in badge)) {
    throw new Error(`Expected badge to contain field "${fieldName}", got ${JSON.stringify(badge)}`);
  }
});
