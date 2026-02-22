import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then(
  /^頁面 "([^"]+)" 的 content protected 應為 (true|false)$/,
  async function (this: CustomWorld, pageIdRef: string, expected: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const page = await this.prisma.post.findUnique({
      where: { id: pageId },
    });
    if (!page || page.type !== 'PAGE') throw new Error(`Page not found: ${pageIdRef}`);

    const actual = page.password != null && page.password !== '';
    const expectedBool = expected === 'true';
    if (actual !== expectedBool) {
      throw new Error(`Expected page content protected to be ${expected}, but was ${actual}`);
    }
  },
);
