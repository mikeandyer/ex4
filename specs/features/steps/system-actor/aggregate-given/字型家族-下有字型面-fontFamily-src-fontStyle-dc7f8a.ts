import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

function fontFaceRefToUuid(ref: string): string {
  const match = ref.match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0008-${String(num).padStart(12, '0')}`;
  }
  return ref;
}

Given('字型家族 {string} 下有字型面 {string}，fontFamily {string} src {string} fontStyle {string} fontWeight {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string) {
  const fontFamilyId = this.ids.get(param1) ?? param1;
  const faceId = fontFaceRefToUuid(param2);
  await this.prisma.fontFace.upsert({
    where: { id: faceId },
    update: { fontFamilyId, fontFamilyCss: param3, src: param4, fontStyle: param5, fontWeight: param6 },
    create: { id: faceId, fontFamilyId, fontFamilyCss: param3, src: param4, fontStyle: param5, fontWeight: param6 },
  });
  this.ids.set(param2, faceId);
});
