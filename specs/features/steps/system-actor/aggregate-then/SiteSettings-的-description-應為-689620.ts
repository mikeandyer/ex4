import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('SiteSettings 的 description 應為 {string}', async function (this: CustomWorld, param1: string) {
    const data = (this.lastResult ?? this.queryResult) as Record<string, unknown>;
    if (!data) throw new Error('沒有設定結果');
    const actual = String(data['description'] ?? '');
    if (actual !== param1) throw new Error(`Expected description "${param1}", got "${actual}"`);
});
