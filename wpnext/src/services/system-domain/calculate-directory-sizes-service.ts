import { PrismaClient } from '@generated/prisma';

export interface CalculateDirectorySizesCommand {
  directorySizes?: Array<{ directory: string; size: string; debug: string }>;
  [key: string]: unknown;
}

export interface DirectorySize {
  path: string;
  size: number;
}

export interface SizeWithDebug {
  size: number;
  debug: string;
}

export interface CalculateDirectorySizesResult {
  total_size: SizeWithDebug;
  directories: DirectorySize[];
  [key: string]: unknown;
}

function formatBytesToMb(bytes: number): string {
  const mb = bytes / (1024 * 1024);
  return `${mb.toFixed(2)} MB`;
}

export class CalculateDirectorySizesService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: CalculateDirectorySizesCommand): Promise<CalculateDirectorySizesResult> {
    const directorySizes = cmd.directorySizes;
    if (!directorySizes || directorySizes.length === 0) {
      return {
        total_size: { size: 0, debug: '0.00 MB' },
        directories: [],
      };
    }

    const result: Record<string, SizeWithDebug> = {};
    let totalSize = 0;
    const directories: DirectorySize[] = [];

    for (const row of directorySizes) {
      const size = Number(row.size) || 0;
      result[row.directory] = { size, debug: row.debug };
      totalSize += size;
      directories.push({ path: row.directory, size });
    }

    result['total_size'] = {
      size: totalSize,
      debug: formatBytesToMb(totalSize),
    };

    return {
      ...result,
      total_size: result['total_size'],
      directories,
    };
  }
}
