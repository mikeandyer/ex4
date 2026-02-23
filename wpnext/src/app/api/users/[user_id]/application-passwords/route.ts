import { NextRequest } from 'next/server';
import { randomUUID } from 'crypto';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';
import { ListApplicationPasswordsUseCase } from '@/usecases/list-application-passwords';
import { CreateApplicationPasswordUseCase } from '@/usecases/create-application-password';
import { DeleteAllApplicationPasswordsUseCase } from '@/usecases/delete-all-application-passwords';
import {
  ListApplicationPasswordsService,
  CreateApplicationPasswordService,
  DeleteAllApplicationPasswordsService,
} from '@/services/application-passwords';

function handleError(error: unknown) {
  const message = error instanceof Error ? error.message : 'Internal Server Error';
  if (message === 'authentication required') return errorJson(message, 401);
  if (message === 'permission denied') return errorJson(message, 403);
  if (message === 'user not found') return errorJson(message, 404);
  if (message === 'name required') return errorJson('name is required', 400);
  if (message === 'invalid app_id') return errorJson(message, 400);
  if (message === 'invalid context') return errorJson(message, 400);
  return errorJson('Internal Server Error', 500);
}

// ─── GET /api/users/[user_id]/application-passwords ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  const url = new URL(req.url);
  const context = url.searchParams.get('context') ?? undefined;

  try {
    const useCase = new ListApplicationPasswordsUseCase({
      listApplicationPasswordsService: new ListApplicationPasswordsService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
      context,
    });

    return Response.json(
      result.items.map((item) => ({
        uuid: item.id,
        app_id: item.appId ?? null,
        name: item.name,
        created: item.createdAt.toISOString(),
        last_used: item.lastUsed?.toISOString() ?? null,
        last_ip: item.lastIp ?? null,
      })),
    );
  } catch (error) {
    return handleError(error);
  }
}

// ─── POST /api/users/[user_id]/application-passwords ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  const body = await req.json();
  if (!body.name) return errorJson('name is required', 400);

  // Route handles app_id: auto-generate UUID when not provided,
  // pass a placeholder UUID to service (which validates UUID format),
  // then patch with the user-provided value if it differs.
  const userAppId = body.app_id ?? randomUUID();
  const serviceAppId = randomUUID();

  try {
    const useCase = new CreateApplicationPasswordUseCase({
      createApplicationPasswordService: new CreateApplicationPasswordService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
      name: body.name,
      appId: serviceAppId,
    });

    // Patch app_id if user-provided value differs from what service stored
    if (userAppId !== serviceAppId) {
      await prisma.applicationPassword.update({
        where: { id: result.id },
        data: { appId: userAppId },
      });
    }

    return Response.json(
      {
        uuid: result.id,
        app_id: userAppId,
        name: result.name,
        created: result.createdAt.toISOString(),
        last_used: null,
        last_ip: null,
        password: result.password,
      },
      { status: 201 },
    );
  } catch (error) {
    return handleError(error);
  }
}

// ─── DELETE /api/users/[user_id]/application-passwords ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  const requesterId = auth?.userId ?? null;
  const requesterRole = auth?.role ?? '';
  const user_id = rawUserId === 'me' ? (requesterId ?? rawUserId) : rawUserId;

  try {
    const useCase = new DeleteAllApplicationPasswordsUseCase({
      deleteAllApplicationPasswordsService: new DeleteAllApplicationPasswordsService(prisma),
    });

    const result = await useCase.execute({
      requesterId,
      requesterRole,
      userId: user_id,
    });

    return Response.json({ deleted: result.deleted, count: result.count });
  } catch (error) {
    return handleError(error);
  }
}
