import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('SiteSettings 的 site_icon 應為 {int}', async function (this: CustomWorld, param1: number) {
    const data = (this.lastResult ?? this.queryResult) as Record<string, unknown>;
    if (!data) throw new Error('沒有設定結果');
    const actual = Number(data['site_icon']);
    if (actual !== param1) throw new Error(`Expected site_icon ${param1}, got ${actual}`);
});
