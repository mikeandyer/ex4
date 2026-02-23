import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('SiteSettings 的 title 應為 {string}', async function (this: CustomWorld, param1: string) {
    const data = (this.lastResult ?? this.queryResult) as Record<string, unknown>;
    if (!data) throw new Error('沒有設定結果');
    const actual = String(data['title'] ?? '');
    if (actual !== param1) throw new Error(`Expected title "${param1}", got "${actual}"`);
});
