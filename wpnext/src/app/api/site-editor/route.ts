import { NextResponse } from "next/server";
import { readFile, writeFile, mkdir } from "fs/promises";
import { join } from "path";

const DATA_DIR = join(process.cwd(), ".data");
const FILE_PATH = join(DATA_DIR, "site-editor.json");

interface SiteEditorData {
  html: string;
  css: string;
  gjsData: string; // GrapeJS project JSON for re-editing
  published: boolean;
  updatedAt: string;
}

async function readData(): Promise<SiteEditorData | null> {
  try {
    const raw = await readFile(FILE_PATH, "utf-8");
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

async function writeData(data: SiteEditorData): Promise<void> {
  await mkdir(DATA_DIR, { recursive: true });
  await writeFile(FILE_PATH, JSON.stringify(data, null, 2), "utf-8");
}

// GET — load saved editor content
export async function GET() {
  const data = await readData();
  if (!data) {
    return NextResponse.json({ html: "", css: "", gjsData: "", published: false });
  }
  return NextResponse.json(data);
}

// PUT — save editor content
export async function PUT(request: Request) {
  const body = await request.json();
  const { html, css, gjsData, published } = body;

  const data: SiteEditorData = {
    html: html ?? "",
    css: css ?? "",
    gjsData: gjsData ?? "",
    published: published ?? false,
    updatedAt: new Date().toISOString(),
  };

  await writeData(data);
  return NextResponse.json({ success: true, ...data });
}
