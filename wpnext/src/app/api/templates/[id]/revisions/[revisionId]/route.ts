import { NextRequest } from 'next/server';

export async function GET(
  _req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  await params;
  return Response.json({ message: 'not implemented' }, { status: 404 });
}

export async function POST(
  _req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  await params;
  return Response.json({ message: 'not implemented' }, { status: 404 });
}

export async function DELETE(
  _req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  await params;
  return Response.json({ message: 'not implemented' }, { status: 404 });
}
