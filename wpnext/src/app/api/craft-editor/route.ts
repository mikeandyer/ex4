import { NextResponse } from "next/server";
import { readFile, writeFile, mkdir } from "fs/promises";
import { join } from "path";

const DATA_DIR = join(process.cwd(), ".data");
const FILE_PATH = join(DATA_DIR, "craft-editor.json");

interface CraftEditorData {
  craftState: string; // serialized CraftJS JSON
  published: boolean;
  updatedAt: string;
}

async function readData(): Promise<CraftEditorData | null> {
  try {
    const raw = await readFile(FILE_PATH, "utf-8");
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

async function writeData(data: CraftEditorData): Promise<void> {
  await mkdir(DATA_DIR, { recursive: true });
  await writeFile(FILE_PATH, JSON.stringify(data, null, 2), "utf-8");
}

// GET — load saved editor content
export async function GET() {
  const data = await readData();
  if (!data) {
    return NextResponse.json({ craftState: "", published: false });
  }
  return NextResponse.json(data);
}

// PUT — save editor content
export async function PUT(request: Request) {
  const body = await request.json();
  const { craftState, published } = body;

  const data: CraftEditorData = {
    craftState: craftState ?? "",
    published: published ?? false,
    updatedAt: new Date().toISOString(),
  };

  await writeData(data);
  return NextResponse.json({ success: true, ...data });
}
