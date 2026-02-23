import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('外掛 {string} 的 plugin 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const id = this.ids.get(param1) ?? param1;
  const record = await this.prisma.plugin.findUnique({ where: { id } });
  if (!record) throw new Error(`Plugin ${param1} not found`);
  const actual = record.id;
  assert.strictEqual(actual, param2, `Expected plugin to be ${param2}, got ${actual}`);
});
