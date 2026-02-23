import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部佈景模式目錄無任何模式', async function (this: CustomWorld) {
  this.memo.set('patternDirectory', []);
  this.memo.set('patterns', []);
});
