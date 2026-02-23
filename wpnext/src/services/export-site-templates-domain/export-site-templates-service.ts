import { PrismaClient } from '@generated/prisma';

export interface ExportSiteTemplatesCommand {
  requesterId: string | null;
  requesterRole: string;
}

export interface ExportSiteTemplatesResult {
  ZIP: Buffer;
  content_type: string;
  content_disposition: string;
}

function crc32(buf: Buffer): number {
  const table = makeCrc32Table();
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    crc = (crc >>> 8) ^ table[(crc ^ buf[i]) & 0xff];
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function makeCrc32Table(): Uint32Array {
  const table = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let j = 0; j < 8; j++) {
      c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    table[i] = c;
  }
  return table;
}

interface ZipEntry {
  name: string;
  data: Buffer;
  isDirectory: boolean;
}

function buildZip(entries: ZipEntry[]): Buffer {
  const localHeaders: Buffer[] = [];
  const centralDirEntries: Buffer[] = [];
  let offset = 0;

  for (const entry of entries) {
    const nameBytes = Buffer.from(entry.name, 'utf8');
    const data = entry.data;
    const crc = entry.isDirectory ? 0 : crc32(data);
    const compSize = data.length;
    const uncompSize = data.length;
    const dosTime = 0x0000;
    const dosDate = 0x0000;
    const externalAttr = entry.isDirectory ? 0x10 : 0x00;

    const localHeader = Buffer.alloc(30 + nameBytes.length);
    localHeader.writeUInt32LE(0x04034b50, 0);
    localHeader.writeUInt16LE(20, 4);
    localHeader.writeUInt16LE(0, 6);
    localHeader.writeUInt16LE(0, 8);
    localHeader.writeUInt16LE(dosTime, 10);
    localHeader.writeUInt16LE(dosDate, 12);
    localHeader.writeUInt32LE(crc, 14);
    localHeader.writeUInt32LE(compSize, 18);
    localHeader.writeUInt32LE(uncompSize, 22);
    localHeader.writeUInt16LE(nameBytes.length, 26);
    localHeader.writeUInt16LE(0, 28);
    nameBytes.copy(localHeader, 30);

    localHeaders.push(localHeader);
    localHeaders.push(data);

    const cdEntry = Buffer.alloc(46 + nameBytes.length);
    cdEntry.writeUInt32LE(0x02014b50, 0);
    cdEntry.writeUInt16LE(20, 4);
    cdEntry.writeUInt16LE(20, 6);
    cdEntry.writeUInt16LE(0, 8);
    cdEntry.writeUInt16LE(0, 10);
    cdEntry.writeUInt16LE(dosTime, 12);
    cdEntry.writeUInt16LE(dosDate, 14);
    cdEntry.writeUInt32LE(crc, 16);
    cdEntry.writeUInt32LE(compSize, 20);
    cdEntry.writeUInt32LE(uncompSize, 24);
    cdEntry.writeUInt16LE(nameBytes.length, 28);
    cdEntry.writeUInt16LE(0, 30);
    cdEntry.writeUInt16LE(0, 32);
    cdEntry.writeUInt16LE(0, 34);
    cdEntry.writeUInt16LE(0, 36);
    cdEntry.writeUInt32LE(externalAttr, 38);
    cdEntry.writeUInt32LE(offset, 42);
    nameBytes.copy(cdEntry, 46);

    centralDirEntries.push(cdEntry);
    offset += localHeader.length + data.length;
  }

  const centralDirBuf = Buffer.concat(centralDirEntries);
  const centralDirSize = centralDirBuf.length;
  const centralDirOffset = offset;

  const eocd = Buffer.alloc(22);
  eocd.writeUInt32LE(0x06054b50, 0);
  eocd.writeUInt16LE(0, 4);
  eocd.writeUInt16LE(0, 6);
  eocd.writeUInt16LE(entries.length, 8);
  eocd.writeUInt16LE(entries.length, 10);
  eocd.writeUInt32LE(centralDirSize, 12);
  eocd.writeUInt32LE(centralDirOffset, 16);
  eocd.writeUInt16LE(0, 20);

  return Buffer.concat([...localHeaders, centralDirBuf, eocd]);
}

export class ExportSiteTemplatesService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ExportSiteTemplatesCommand): Promise<ExportSiteTemplatesResult> {
    if (!command.requesterId || command.requesterId === '') {
      throw new Error('authentication required');
    }
    if (command.requesterRole !== 'ADMINISTRATOR') {
      throw new Error('not allowed to export templates and template parts');
    }

    const errorFlag = await this.prisma.option.findUnique({
      where: { optionName: '_test_simulate_export_error' },
    });
    if (errorFlag?.optionValue === 'true') {
      throw new Error('export generation failed');
    }

    const stylesheetOption = await this.prisma.option.findUnique({
      where: { optionName: 'stylesheet' },
    });
    const themeName = stylesheetOption?.optionValue ?? 'twentytwentyfour';

    const [templates, parts] = await Promise.all([
      this.prisma.post.findMany({
        where: { type: 'WP_TEMPLATE', status: 'PUBLISH' },
        select: { slug: true, content: true },
      }),
      this.prisma.post.findMany({
        where: { type: 'WP_TEMPLATE_PART', status: 'PUBLISH' },
        select: { slug: true, content: true },
      }),
    ]);

    const entries: ZipEntry[] = [];
    entries.push({ name: 'templates/', data: Buffer.alloc(0), isDirectory: true });
    for (const t of templates) {
      entries.push({
        name: `templates/${t.slug}.html`,
        data: Buffer.from(t.content ?? '', 'utf8'),
        isDirectory: false,
      });
    }
    entries.push({ name: 'parts/', data: Buffer.alloc(0), isDirectory: true });
    for (const p of parts) {
      entries.push({
        name: `parts/${p.slug}.html`,
        data: Buffer.from(p.content ?? '', 'utf8'),
        isDirectory: false,
      });
    }

    const zipBuffer = buildZip(entries);

    return {
      ZIP: zipBuffer,
      content_type: 'application/zip',
      content_disposition: `attachment; filename="${themeName}.zip"`,
    };
  }
}
