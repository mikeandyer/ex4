import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊靜態區塊 {string}', async function (this: CustomWorld, blockName: string) {
  await this.prisma.blockType.upsert({
    where: { name: blockName },
    update: { isDynamic: false },
    create: {
      name: blockName,
      title: blockName,
      isDynamic: false,
      attributes: {},
      providesContext: {},
      usesContext: [],
      supports: {},
      keywords: [],
      styles: [],
      variations: [],
      editorScriptHandles: [],
      scriptHandles: [],
      viewScriptHandles: [],
      editorStyleHandles: [],
      styleHandles: [],
    },
  });
});
