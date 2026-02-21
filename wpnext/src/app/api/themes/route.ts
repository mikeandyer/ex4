import { NextRequest } from 'next/server';

export async function GET(_req: NextRequest) {
  return Response.json({ message: 'not implemented' }, { status: 404 });
}

export async function POST(_req: NextRequest) {
  return Response.json({ message: 'not implemented' }, { status: 404 });
}
