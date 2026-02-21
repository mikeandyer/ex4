import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── WordPress built-in post types (code-registered, no DB) ───
// Matches the WordPress REST API reference for /wp/v2/types

interface PostTypeData {
  slug: string;
  name: string;
  description: string;
  hierarchical: boolean;
  has_archive: boolean;
  taxonomies: string[];
  rest_base: string;
  rest_namespace: string;
  icon: string | null;
  // edit-only fields
  viewable: boolean;
  capabilities: Record<string, string>;
  supports: Record<string, boolean>;
  labels: Record<string, string>;
  visibility: Record<string, boolean>;
}

const BUILTIN_POST_TYPES: Record<string, PostTypeData> = {
  post: {
    slug: 'post',
    name: 'Posts',
    description: 'Standard WordPress post type for blog content.',
    hierarchical: false,
    has_archive: false,
    taxonomies: ['category', 'post_tag'],
    rest_base: 'posts',
    rest_namespace: 'wp/v2',
    icon: 'dashicons-admin-post',
    viewable: true,
    capabilities: {
      edit_post: 'edit_post',
      read_post: 'read_post',
      delete_post: 'delete_post',
      edit_posts: 'edit_posts',
      edit_others_posts: 'edit_others_posts',
      publish_posts: 'publish_posts',
      read_private_posts: 'read_private_posts',
    },
    supports: {
      title: true,
      editor: true,
      excerpt: true,
      thumbnail: true,
      comments: true,
      trackbacks: true,
      'custom-fields': true,
      revisions: true,
      'post-formats': true,
      author: true,
    },
    labels: {
      name: 'Posts',
      singular_name: 'Post',
      add_new: 'Add New',
      add_new_item: 'Add New Post',
      edit_item: 'Edit Post',
      new_item: 'New Post',
      view_item: 'View Post',
      search_items: 'Search Posts',
      not_found: 'No posts found.',
      not_found_in_trash: 'No posts found in Trash.',
    },
    visibility: {
      show_in_nav_menus: true,
      show_ui: true,
      show_in_menu: true,
      show_in_admin_bar: true,
      show_in_rest: true,
      publicly_queryable: true,
      exclude_from_search: false,
      public: true,
    },
  },
  page: {
    slug: 'page',
    name: 'Pages',
    description: 'WordPress page post type for static content.',
    hierarchical: true,
    has_archive: false,
    taxonomies: [],
    rest_base: 'pages',
    rest_namespace: 'wp/v2',
    icon: 'dashicons-admin-page',
    viewable: true,
    capabilities: {
      edit_post: 'edit_page',
      read_post: 'read_page',
      delete_post: 'delete_page',
      edit_posts: 'edit_pages',
      edit_others_posts: 'edit_others_pages',
      publish_posts: 'publish_pages',
      read_private_posts: 'read_private_pages',
    },
    supports: {
      title: true,
      editor: true,
      thumbnail: true,
      'page-attributes': true,
      comments: true,
      revisions: true,
      'custom-fields': true,
      author: true,
    },
    labels: {
      name: 'Pages',
      singular_name: 'Page',
      add_new: 'Add New',
      add_new_item: 'Add New Page',
      edit_item: 'Edit Page',
      new_item: 'New Page',
      view_item: 'View Page',
      search_items: 'Search Pages',
      not_found: 'No pages found.',
      not_found_in_trash: 'No pages found in Trash.',
    },
    visibility: {
      show_in_nav_menus: false,
      show_ui: true,
      show_in_menu: true,
      show_in_admin_bar: true,
      show_in_rest: true,
      publicly_queryable: true,
      exclude_from_search: false,
      public: true,
    },
  },
  attachment: {
    slug: 'attachment',
    name: 'Media',
    description: 'WordPress attachment post type for media files.',
    hierarchical: false,
    has_archive: false,
    taxonomies: [],
    rest_base: 'media',
    rest_namespace: 'wp/v2',
    icon: 'dashicons-admin-media',
    viewable: true,
    capabilities: {
      edit_post: 'edit_post',
      read_post: 'read_post',
      delete_post: 'delete_post',
      edit_posts: 'upload_files',
      edit_others_posts: 'edit_others_posts',
      publish_posts: 'upload_files',
      read_private_posts: 'read_private_posts',
    },
    supports: {
      title: true,
      author: true,
      comments: false,
    },
    labels: {
      name: 'Media',
      singular_name: 'Media Item',
      add_new: 'Add New',
      add_new_item: 'Add New Media File',
      edit_item: 'Edit Media',
      new_item: 'New Media File',
      view_item: 'View Attachment Page',
      search_items: 'Search Media',
      not_found: 'No media found.',
      not_found_in_trash: 'No media found in Trash.',
    },
    visibility: {
      show_in_nav_menus: false,
      show_ui: true,
      show_in_menu: false,
      show_in_admin_bar: false,
      show_in_rest: true,
      publicly_queryable: true,
      exclude_from_search: false,
      public: true,
    },
  },
};

/** Load custom (non-builtin) post types from the Option table. */
async function loadCustomTypes(): Promise<Record<string, PostTypeData>> {
  try {
    const options = await prisma.option.findMany({
      where: { optionName: { startsWith: 'post_type_' } },
    });
    const result: Record<string, PostTypeData> = {};
    for (const opt of options) {
      if (opt.optionValue) {
        const typeData = JSON.parse(opt.optionValue) as PostTypeData;
        const slug = opt.optionName.replace('post_type_', '');
        // Only include if not a builtin (to avoid overwriting)
        if (!BUILTIN_POST_TYPES[slug]) {
          result[slug] = typeData;
        }
      }
    }
    return result;
  } catch {
    return {};
  }
}

function serializeType(type: PostTypeData, context: string): Record<string, unknown> {
  if (context === 'embed') {
    return {
      name: type.name,
      slug: type.slug,
      icon: type.icon,
    };
  }

  const base: Record<string, unknown> = {
    name: type.name,
    slug: type.slug,
    description: type.description,
    hierarchical: type.hierarchical,
    has_archive: type.has_archive,
    taxonomies: type.taxonomies,
    rest_base: type.rest_base,
    rest_namespace: type.rest_namespace,
    icon: type.icon,
  };

  if (context === 'edit') {
    base.viewable = type.viewable;
    base.capabilities = type.capabilities;
    base.supports = type.supports;
    base.labels = type.labels;
    base.visibility = type.visibility;
  }

  return base;
}

// ─── GET /api/post-types ───
// All roles (including unauthenticated) can view the list in view/embed context
// edit context requires authentication and Contributor+
export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  // edit context requires authentication
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  // Merge builtin types with any custom types from the Option table
  const customTypes = await loadCustomTypes();
  const allTypes = { ...BUILTIN_POST_TYPES, ...customTypes };

  const result: Record<string, unknown> = {};
  for (const [slug, type] of Object.entries(allTypes)) {
    result[slug] = serializeType(type, context);
  }

  return Response.json(result);
}
