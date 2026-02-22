import { randomUUID } from 'node:crypto';
import { PrismaClient } from '@generated/prisma';
import {
  checkApplicationPasswordPermission,
  isValidUuid,
} from './application-password-permissions';

export interface CreateApplicationPasswordCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
  name: string;
  appId?: string | null;
}

export interface CreateApplicationPasswordResult {
  id: string;
  appId: string;
  name: string;
  password: string;
  createdAt: Date;
}

function hashPassword(plain: string): string {
  return `hash_${plain}`;
}

export class CreateApplicationPasswordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(
    command: CreateApplicationPasswordCommand,
  ): Promise<CreateApplicationPasswordResult> {
    await checkApplicationPasswordPermission(
      this.prisma,
      command.requesterId,
      command.requesterRole,
      command.userId,
    );

    const targetUser = await this.prisma.user.findUnique({
      where: { id: command.userId },
    });
    if (!targetUser) {
      throw new Error('user not found');
    }

    const nameTrimmed = command.name?.trim() ?? '';
    if (nameTrimmed.length === 0) {
      throw new Error('name required');
    }

    if (command.appId != null && command.appId !== '') {
      if (!isValidUuid(command.appId)) {
        throw new Error('invalid app_id');
      }
    }

    const id = randomUUID();
    const appIdValue = command.appId != null && command.appId !== '' ? command.appId : null;
    const plainPassword = randomUUID().replace(/-/g, '');
    const passwordHash = hashPassword(plainPassword);

    await this.prisma.applicationPassword.create({
      data: {
        id,
        userId: command.userId,
        name: nameTrimmed,
        appId: appIdValue,
        passwordHash,
      },
    });

    const created = await this.prisma.applicationPassword.findUniqueOrThrow({
      where: { id },
    });

    return {
      id: created.id,
      appId: created.appId ?? '',
      name: created.name,
      password: plainPassword,
      createdAt: created.createdAt,
    };
  }
}
