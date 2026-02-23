import { PrismaClient } from '@generated/prisma';

export interface ResolveBlockTypeCommand {
  blockName: string;
  context?: string;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class ResolveBlockTypeService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveBlockTypeCommand): Promise<Record<string, unknown>> {
    const { blockName, context = 'view' } = command;

    if (blockName == null || blockName === '') {
      throw new Error('block name is required');
    }

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const hasSlash = blockName.includes('/');

    if (hasSlash) {
      const blockType = await this.prisma.blockType.findUnique({
        where: { name: blockName },
      });
      if (!blockType) {
        throw new Error('block type not found');
      }
      return this.serializeBlockType(blockType, context);
    }

    const blockTypes = await this.prisma.blockType.findMany({
      where: { name: { startsWith: `${blockName}/` } },
    });
    if (blockTypes.length === 0) {
      throw new Error('namespace not found');
    }
    return this.serializeBlockType(blockTypes[0], context);
  }

  private serializeBlockType(
    bt: {
      name: string;
      title: string;
      description: string;
      icon: string | null;
      category: string | null;
      apiVersion: number;
      attributes: unknown;
      providesContext: unknown;
      usesContext: unknown;
      supports: unknown;
      isDynamic: boolean;
      parent: unknown;
      ancestor: unknown;
      keywords: unknown;
      textdomain: string | null;
      styles: unknown;
      variations: unknown;
      example: unknown;
      editorScriptHandles: unknown;
      scriptHandles: unknown;
      viewScriptHandles: unknown;
      editorStyleHandles: unknown;
      styleHandles: unknown;
    },
    context: string,
  ): Record<string, unknown> {
    const embed: Record<string, unknown> = {
      api_version: bt.apiVersion,
      title: bt.title,
      name: bt.name,
    };

    if (context === 'embed') {
      return embed;
    }

    const full: Record<string, unknown> = {
      ...embed,
      description: bt.description,
      icon: bt.icon,
      category: bt.category,
      attributes: bt.attributes,
      provides_context: bt.providesContext,
      uses_context: bt.usesContext,
      supports: bt.supports,
      is_dynamic: bt.isDynamic,
      parent: bt.parent,
      ancestor: bt.ancestor,
      keywords: bt.keywords,
      textdomain: bt.textdomain,
      styles: bt.styles,
      variations: bt.variations,
      example: bt.example,
      editor_script_handles: bt.editorScriptHandles,
      script_handles: bt.scriptHandles,
      view_script_handles: bt.viewScriptHandles,
      editor_style_handles: bt.editorStyleHandles,
      style_handles: bt.styleHandles,
    };

    if (context === 'edit') {
      return full;
    }

    return full;
  }
}
