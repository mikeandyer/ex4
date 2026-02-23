import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';
import { GetApplicationPasswordUseCase } from '@/usecases/get-application-password';
import { UpdateApplicationPasswordUseCase } from '@/usecases/update-application-password';
import { DeleteApplicationPasswordUseCase } from '@/usecases/delete-application-password';
import {
  GetApplicationPasswordService,
  UpdateApplicationPasswordService,
  DeleteApplicationPasswordService,
} from '@/services/application-passwords';

function handleError(error: unknown) {
  const message = error instanceof Error ? error.message : 'Internal Server Error';
  if (message === 'authentication required') return errorJson(message, 401);
  if (message === 'permission denied') return errorJson(message, 403);
  if (message === 'user not found') return errorJson(message, 404);
  if (message === 'application password not found') return errorJson(message, 404);
  return errorJson('Internal Server Error', 500);
}

// ─── GET /api/users/[user_id]/application-passwords/[uuid] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  try {
    const useCase = new GetApplicationPasswordUseCase({
      getApplicationPasswordService: new GetApplicationPasswordService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
      uuid,
    });

    return Response.json({
      uuid: result.id,
      app_id: result.appId ?? null,
      name: result.name,
      created: result.createdAt.toISOString(),
      last_used: result.lastUsed?.toISOString() ?? null,
      last_ip: result.lastIp ?? null,
    });
  } catch (error) {
    return handleError(error);
  }
}

// ─── PUT /api/users/[user_id]/application-passwords/[uuid] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  const body = await req.json();

  try {
    const useCase = new UpdateApplicationPasswordUseCase({
      updateApplicationPasswordService: new UpdateApplicationPasswordService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
      uuid,
      name: body.name,
    });

    return Response.json({
      uuid: result.id,
      app_id: result.appId ?? null,
      name: result.name,
      created: result.createdAt.toISOString(),
    });
  } catch (error) {
    return handleError(error);
  }
}

// ─── DELETE /api/users/[user_id]/application-passwords/[uuid] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  try {
    const useCase = new DeleteApplicationPasswordUseCase({
      deleteApplicationPasswordService: new DeleteApplicationPasswordService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
      uuid,
    });

    return Response.json({ deleted: result.deleted });
  } catch (error) {
    return handleError(error);
  }
}
