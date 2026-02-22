import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^設定 "([^"]*)" 應為 (\d+)$/, async function (this: CustomWorld, key: string, expected: number) {
  const option = await this.prisma.option.findUnique({ where: { optionName: key } });
  assert.ok(option, `找不到設定 "${key}"`);
  assert.strictEqual(Number(option.optionValue), expected, `設定 "${key}" 預期 ${expected}，實際 "${option.optionValue}"`);
});
