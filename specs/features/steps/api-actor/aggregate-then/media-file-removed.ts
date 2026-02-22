import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { CustomWorld } from '@support/world';

Then('媒體 {string} 的實體檔案應已從磁碟移除', async function (this: CustomWorld, mediaId: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbId, metaKey: '_wp_attached_file' } },
  });
  if (!meta || !meta.metaValue) {
    return;
  }
  const uploadDir = process.env.UPLOAD_DIR ?? path.join(process.cwd(), 'uploads');
  const filePath = path.join(uploadDir, meta.metaValue);
  assert.ok(
    !fs.existsSync(filePath),
    `媒體 '${mediaId}' 的實體檔案 '${filePath}' 應已被移除，但仍存在於磁碟`
  );
});
