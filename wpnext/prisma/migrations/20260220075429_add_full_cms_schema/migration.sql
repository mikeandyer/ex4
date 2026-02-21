-- CreateEnum
CREATE TYPE "CommentStatus" AS ENUM ('APPROVE', 'HOLD', 'SPAM', 'TRASH');

-- CreateEnum
CREATE TYPE "CommentType" AS ENUM ('COMMENT', 'PINGBACK', 'TRACKBACK');

-- CreateEnum
CREATE TYPE "TemplateArea" AS ENUM ('HEADER', 'FOOTER', 'SIDEBAR', 'UNCATEGORIZED');

-- AlterEnum
ALTER TYPE "PostStatus" ADD VALUE 'INHERIT';
ALTER TYPE "PostStatus" ADD VALUE 'AUTO_DRAFT';

-- AlterEnum
ALTER TYPE "PostType" ADD VALUE 'WP_BLOCK';
ALTER TYPE "PostType" ADD VALUE 'WP_NAVIGATION';
ALTER TYPE "PostType" ADD VALUE 'WP_TEMPLATE';
ALTER TYPE "PostType" ADD VALUE 'WP_TEMPLATE_PART';
ALTER TYPE "PostType" ADD VALUE 'WP_GLOBAL_STYLES';
ALTER TYPE "PostType" ADD VALUE 'NAV_MENU_ITEM';

-- AlterEnum
ALTER TYPE "TaxonomyType" ADD VALUE 'NAV_MENU';

-- DropIndex
DROP INDEX "posts_slug_key";

-- DropIndex
DROP INDEX "terms_slug_key";

-- AlterTable
ALTER TABLE "posts" ADD COLUMN     "mime_type" TEXT;

-- AlterTable
ALTER TABLE "users" DROP COLUMN "role",
ADD COLUMN     "description" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "first_name" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "last_name" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "locale" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "nickname" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "registered_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
ADD COLUMN     "roles" JSONB NOT NULL DEFAULT '["SUBSCRIBER"]',
ADD COLUMN     "slug" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "url" TEXT NOT NULL DEFAULT '';

-- Remove temporary default from slug (schema defines it as required with no default)
ALTER TABLE "users" ALTER COLUMN "slug" DROP DEFAULT;

-- CreateTable
CREATE TABLE "user_meta" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "meta_key" TEXT NOT NULL,
    "meta_value" TEXT,

    CONSTRAINT "user_meta_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "term_meta" (
    "id" TEXT NOT NULL,
    "term_id" TEXT NOT NULL,
    "meta_key" TEXT NOT NULL,
    "meta_value" TEXT,

    CONSTRAINT "term_meta_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comments" (
    "id" TEXT NOT NULL,
    "post_id" TEXT NOT NULL,
    "author_id" TEXT,
    "parent_id" TEXT,
    "author_name" TEXT NOT NULL DEFAULT '',
    "author_email" TEXT NOT NULL DEFAULT '',
    "author_url" TEXT NOT NULL DEFAULT '',
    "author_ip" TEXT,
    "author_user_agent" TEXT,
    "content" TEXT NOT NULL,
    "status" "CommentStatus" NOT NULL DEFAULT 'HOLD',
    "type" "CommentType" NOT NULL DEFAULT 'COMMENT',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at_gmt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "comments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comment_meta" (
    "id" TEXT NOT NULL,
    "comment_id" TEXT NOT NULL,
    "meta_key" TEXT NOT NULL,
    "meta_value" TEXT,

    CONSTRAINT "comment_meta_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "options" (
    "id" TEXT NOT NULL,
    "option_name" TEXT NOT NULL,
    "option_value" TEXT,
    "autoload" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "options_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "application_passwords" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "app_id" TEXT,
    "password_hash" TEXT NOT NULL,
    "last_used" TIMESTAMP(3),
    "last_ip" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "application_passwords_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sidebars" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "class" TEXT NOT NULL DEFAULT '',
    "before_widget" TEXT NOT NULL DEFAULT '',
    "after_widget" TEXT NOT NULL DEFAULT '',
    "before_title" TEXT NOT NULL DEFAULT '',
    "after_title" TEXT NOT NULL DEFAULT '',
    "status" TEXT NOT NULL DEFAULT 'active',

    CONSTRAINT "sidebars_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "widgets" (
    "id" TEXT NOT NULL,
    "id_base" TEXT NOT NULL,
    "sidebar_id" TEXT NOT NULL,
    "instance" JSONB,
    "sort_order" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "widgets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "font_families" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "font_family" TEXT NOT NULL,
    "preview" TEXT,
    "theme_json_version" INTEGER NOT NULL DEFAULT 3,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "font_families_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "font_faces" (
    "id" TEXT NOT NULL,
    "font_family_id" TEXT NOT NULL,
    "font_family_css" TEXT NOT NULL,
    "src" TEXT NOT NULL,
    "font_style" TEXT DEFAULT 'normal',
    "font_weight" TEXT DEFAULT '400',
    "font_display" TEXT DEFAULT 'auto',
    "font_stretch" TEXT DEFAULT 'normal',
    "ascent_override" TEXT,
    "descent_override" TEXT,
    "font_variant" TEXT,
    "font_feature_settings" TEXT,
    "font_variation_settings" TEXT,
    "line_gap_override" TEXT,
    "size_adjust" TEXT,
    "unicode_range" TEXT,
    "preview" TEXT,
    "theme_json_version" INTEGER NOT NULL DEFAULT 3,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "font_faces_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "block_types" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "icon" TEXT,
    "category" TEXT,
    "api_version" INTEGER NOT NULL DEFAULT 2,
    "attributes" JSONB NOT NULL DEFAULT '{}',
    "provides_context" JSONB NOT NULL DEFAULT '{}',
    "uses_context" JSONB NOT NULL DEFAULT '[]',
    "supports" JSONB NOT NULL DEFAULT '{}',
    "is_dynamic" BOOLEAN NOT NULL DEFAULT false,
    "parent" JSONB,
    "ancestor" JSONB,
    "keywords" JSONB NOT NULL DEFAULT '[]',
    "textdomain" TEXT,
    "styles" JSONB NOT NULL DEFAULT '[]',
    "variations" JSONB NOT NULL DEFAULT '[]',
    "example" JSONB,
    "editor_script_handles" JSONB NOT NULL DEFAULT '[]',
    "script_handles" JSONB NOT NULL DEFAULT '[]',
    "view_script_handles" JSONB NOT NULL DEFAULT '[]',
    "editor_style_handles" JSONB NOT NULL DEFAULT '[]',
    "style_handles" JSONB NOT NULL DEFAULT '[]',

    CONSTRAINT "block_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "block_patterns" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "content" TEXT NOT NULL,
    "categories" JSONB NOT NULL DEFAULT '[]',
    "keywords" JSONB NOT NULL DEFAULT '[]',
    "block_types" JSONB NOT NULL DEFAULT '[]',
    "viewport_width" INTEGER,
    "inserter" BOOLEAN NOT NULL DEFAULT true,
    "source" TEXT NOT NULL DEFAULT 'core',

    CONSTRAINT "block_patterns_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "block_pattern_categories" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',

    CONSTRAINT "block_pattern_categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "block_directory_items" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "rating" INTEGER NOT NULL DEFAULT 0,
    "rating_count" INTEGER NOT NULL DEFAULT 0,
    "active_installs" INTEGER NOT NULL DEFAULT 0,
    "author" TEXT NOT NULL,
    "icon" TEXT,
    "last_updated" TIMESTAMP(3),
    "humanized_updated" TEXT,
    "author_block_rating" INTEGER NOT NULL DEFAULT 0,
    "author_block_count" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "block_directory_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plugins" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'inactive',
    "version" TEXT,
    "author" TEXT,
    "description" TEXT,
    "plugin_uri" TEXT,
    "author_uri" TEXT,
    "textdomain" TEXT,
    "requires_wp" TEXT,
    "requires_php" TEXT,
    "network_only" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "plugins_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "themes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "stylesheet" TEXT NOT NULL,
    "template" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'inactive',
    "version" TEXT,
    "author" TEXT,
    "author_uri" TEXT,
    "description" TEXT,
    "tags" JSONB,
    "textdomain" TEXT,
    "theme_uri" TEXT,
    "is_block_theme" BOOLEAN NOT NULL DEFAULT false,
    "requires_wp" TEXT,
    "requires_php" TEXT,
    "screenshot" TEXT,
    "theme_supports" JSONB,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "themes_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "user_meta_user_id_meta_key_key" ON "user_meta"("user_id", "meta_key");

-- CreateIndex
CREATE UNIQUE INDEX "term_meta_term_id_meta_key_key" ON "term_meta"("term_id", "meta_key");

-- CreateIndex
CREATE INDEX "comments_post_id_idx" ON "comments"("post_id");

-- CreateIndex
CREATE INDEX "comments_author_id_idx" ON "comments"("author_id");

-- CreateIndex
CREATE INDEX "comments_parent_id_idx" ON "comments"("parent_id");

-- CreateIndex
CREATE UNIQUE INDEX "comment_meta_comment_id_meta_key_key" ON "comment_meta"("comment_id", "meta_key");

-- CreateIndex
CREATE UNIQUE INDEX "options_option_name_key" ON "options"("option_name");

-- CreateIndex
CREATE UNIQUE INDEX "application_passwords_user_id_name_key" ON "application_passwords"("user_id", "name");

-- CreateIndex
CREATE INDEX "widgets_sidebar_id_sort_order_idx" ON "widgets"("sidebar_id", "sort_order");

-- CreateIndex
CREATE UNIQUE INDEX "font_families_slug_key" ON "font_families"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "block_types_name_key" ON "block_types"("name");

-- CreateIndex
CREATE UNIQUE INDEX "block_patterns_name_key" ON "block_patterns"("name");

-- CreateIndex
CREATE UNIQUE INDEX "block_pattern_categories_name_key" ON "block_pattern_categories"("name");

-- CreateIndex
CREATE UNIQUE INDEX "block_directory_items_name_key" ON "block_directory_items"("name");

-- CreateIndex
CREATE UNIQUE INDEX "themes_stylesheet_key" ON "themes"("stylesheet");

-- CreateIndex
CREATE UNIQUE INDEX "posts_slug_type_key" ON "posts"("slug", "type");

-- CreateIndex
CREATE UNIQUE INDEX "users_slug_key" ON "users"("slug");

-- AddForeignKey
ALTER TABLE "user_meta" ADD CONSTRAINT "user_meta_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "posts" ADD CONSTRAINT "posts_featured_media_id_fkey" FOREIGN KEY ("featured_media_id") REFERENCES "posts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "term_meta" ADD CONSTRAINT "term_meta_term_id_fkey" FOREIGN KEY ("term_id") REFERENCES "terms"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "posts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "comments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comment_meta" ADD CONSTRAINT "comment_meta_comment_id_fkey" FOREIGN KEY ("comment_id") REFERENCES "comments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "application_passwords" ADD CONSTRAINT "application_passwords_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "widgets" ADD CONSTRAINT "widgets_sidebar_id_fkey" FOREIGN KEY ("sidebar_id") REFERENCES "sidebars"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "font_faces" ADD CONSTRAINT "font_faces_font_family_id_fkey" FOREIGN KEY ("font_family_id") REFERENCES "font_families"("id") ON DELETE CASCADE ON UPDATE CASCADE;
