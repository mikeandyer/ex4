import { PrismaClient } from '@generated/prisma';

/**
 * Application Password Repository — 封裝 Prisma 操作
 * Red Light 階段建立，供 Domain Services 使用
 */
export class ApplicationPasswordRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async create(data: {
    id?: string;
    userId: string;
    name: string;
    appId?: string | null;
    passwordHash: string;
    lastUsed?: Date | null;
    lastIp?: string | null;
  }) {
    return this.prisma.applicationPassword.create({
      data: {
        id: data.id,
        userId: data.userId,
        name: data.name,
        appId: data.appId ?? null,
        passwordHash: data.passwordHash,
        lastUsed: data.lastUsed ?? null,
        lastIp: data.lastIp ?? null,
      },
    });
  }

  async findByIdAndUserId(id: string, userId: string) {
    return this.prisma.applicationPassword.findFirst({
      where: { id, userId },
    });
  }

  async findByUserId(userId: string) {
    return this.prisma.applicationPassword.findMany({
      where: { userId },
      orderBy: { createdAt: 'asc' },
    });
  }

  async update(id: string, data: { name?: string }) {
    return this.prisma.applicationPassword.update({
      where: { id },
      data,
    });
  }

  async delete(id: string) {
    return this.prisma.applicationPassword.delete({
      where: { id },
    });
  }

  async deleteAllByUserId(userId: string) {
    const result = await this.prisma.applicationPassword.deleteMany({
      where: { userId },
    });
    return result.count;
  }

  async countByUserId(userId: string) {
    return this.prisma.applicationPassword.count({
      where: { userId },
    });
  }
}
