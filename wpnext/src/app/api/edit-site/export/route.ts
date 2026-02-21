import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── ZIP builder helpers ───────────────────────────────────────────────────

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
  name: string;       // e.g. "templates/" or "templates/index.html"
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
    const dosTime = 0x0000;  // 00:00:00
    const dosDate = 0x0000;  // 1980-01-01
    const externalAttr = entry.isDirectory ? 0x10 : 0x00;  // directory flag

    // Local File Header
    const localHeader = Buffer.alloc(30 + nameBytes.length);
    localHeader.writeUInt32LE(0x04034b50, 0);  // signature
    localHeader.writeUInt16LE(20, 4);           // version needed
    localHeader.writeUInt16LE(0, 6);            // flags
    localHeader.writeUInt16LE(0, 8);            // compression method (stored)
    localHeader.writeUInt16LE(dosTime, 10);     // mod time
    localHeader.writeUInt16LE(dosDate, 12);     // mod date
    localHeader.writeUInt32LE(crc, 14);         // CRC-32
    localHeader.writeUInt32LE(compSize, 18);    // compressed size
    localHeader.writeUInt32LE(uncompSize, 22);  // uncompressed size
    localHeader.writeUInt16LE(nameBytes.length, 26);  // file name length
    localHeader.writeUInt16LE(0, 28);           // extra field length
    nameBytes.copy(localHeader, 30);

    localHeaders.push(localHeader);
    localHeaders.push(data);

    // Central Directory Entry
    const cdEntry = Buffer.alloc(46 + nameBytes.length);
    cdEntry.writeUInt32LE(0x02014b50, 0);       // signature
    cdEntry.writeUInt16LE(20, 4);               // version made by
    cdEntry.writeUInt16LE(20, 6);               // version needed
    cdEntry.writeUInt16LE(0, 8);                // flags
    cdEntry.writeUInt16LE(0, 10);               // compression
    cdEntry.writeUInt16LE(dosTime, 12);         // mod time
    cdEntry.writeUInt16LE(dosDate, 14);         // mod date
    cdEntry.writeUInt32LE(crc, 16);             // CRC-32
    cdEntry.writeUInt32LE(compSize, 20);        // compressed size
    cdEntry.writeUInt32LE(uncompSize, 24);      // uncompressed size
    cdEntry.writeUInt16LE(nameBytes.length, 28); // file name length
    cdEntry.writeUInt16LE(0, 30);               // extra field length
    cdEntry.writeUInt16LE(0, 32);               // file comment length
    cdEntry.writeUInt16LE(0, 34);               // disk number start
    cdEntry.writeUInt16LE(0, 36);               // internal attributes
    cdEntry.writeUInt32LE(externalAttr, 38);    // external attributes
    cdEntry.writeUInt32LE(offset, 42);          // relative offset of local header
    nameBytes.copy(cdEntry, 46);

    centralDirEntries.push(cdEntry);
    offset += localHeader.length + data.length;
  }

  const centralDirBuf = Buffer.concat(centralDirEntries);
  const centralDirSize = centralDirBuf.length;
  const centralDirOffset = offset;

  // End of Central Directory Record
  const eocd = Buffer.alloc(22);
  eocd.writeUInt32LE(0x06054b50, 0);             // signature
  eocd.writeUInt16LE(0, 4);                      // disk number
  eocd.writeUInt16LE(0, 6);                      // disk with central dir
  eocd.writeUInt16LE(entries.length, 8);         // entries on disk
  eocd.writeUInt16LE(entries.length, 10);        // total entries
  eocd.writeUInt32LE(centralDirSize, 12);        // central dir size
  eocd.writeUInt32LE(centralDirOffset, 16);      // central dir offset
  eocd.writeUInt16LE(0, 20);                     // comment length

  return Buffer.concat([...localHeaders, centralDirBuf, eocd]);
}

// ─── POST /api/edit-site/export ───────────────────────────────────────────

export async function POST(req: NextRequest) {
  // 1. Authentication
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  // 2. Authorization — only ADMINISTRATOR can export
  if (auth.role !== 'ADMINISTRATOR') {
    return errorJson('not allowed to export templates and template parts', 403);
  }

  try {
    // 3. Check for error simulation flag
    const errorFlag = await prisma.option.findUnique({
      where: { optionName: '_test_simulate_export_error' },
    });
    if (errorFlag?.optionValue === 'true') {
      return errorJson('export generation failed', 500);
    }

    // 4. Get active theme name
    const stylesheetOption = await prisma.option.findUnique({
      where: { optionName: 'stylesheet' },
    });
    const themeName = stylesheetOption?.optionValue ?? 'twentytwentyfour';

    // 5. Fetch published templates and template parts
    const [templates, parts] = await Promise.all([
      prisma.post.findMany({
        where: { type: 'WP_TEMPLATE', status: 'PUBLISH' },
        select: { slug: true, content: true },
      }),
      prisma.post.findMany({
        where: { type: 'WP_TEMPLATE_PART', status: 'PUBLISH' },
        select: { slug: true, content: true },
      }),
    ]);

    // 6. Build ZIP
    const entries: ZipEntry[] = [];

    // templates/ directory entry
    entries.push({ name: 'templates/', data: Buffer.alloc(0), isDirectory: true });
    for (const t of templates) {
      entries.push({
        name: `templates/${t.slug}.html`,
        data: Buffer.from(t.content ?? '', 'utf8'),
        isDirectory: false,
      });
    }

    // parts/ directory entry
    entries.push({ name: 'parts/', data: Buffer.alloc(0), isDirectory: true });
    for (const p of parts) {
      entries.push({
        name: `parts/${p.slug}.html`,
        data: Buffer.from(p.content ?? '', 'utf8'),
        isDirectory: false,
      });
    }

    const zipBuffer = buildZip(entries);

    // 7. Return ZIP response
    return new Response(new Uint8Array(zipBuffer), {
      status: 200,
      headers: {
        'Content-Type': 'application/zip',
        'Content-Disposition': `attachment; filename="${themeName}.zip"`,
      },
    });
  } catch (err) {
    console.error('[edit-site/export] export error:', err);
    return errorJson('export generation failed', 500);
  }
}
