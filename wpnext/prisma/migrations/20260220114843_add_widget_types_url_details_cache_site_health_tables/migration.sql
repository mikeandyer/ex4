-- CreateEnum
CREATE TYPE "SiteHealthStatus" AS ENUM ('GOOD', 'RECOMMENDED', 'CRITICAL');

-- CreateTable
CREATE TABLE "widget_types" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "classname" TEXT,
    "is_multi" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "widget_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "url_details_cache" (
    "id" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "title" TEXT NOT NULL DEFAULT '',
    "icon" TEXT NOT NULL DEFAULT '',
    "description" TEXT NOT NULL DEFAULT '',
    "image" TEXT NOT NULL DEFAULT '',
    "fetched_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "url_details_cache_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "site_health_tests" (
    "id" TEXT NOT NULL,
    "test" TEXT NOT NULL,
    "status" "SiteHealthStatus" NOT NULL,
    "label" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "badge_label" TEXT NOT NULL DEFAULT '',
    "badge_color" TEXT NOT NULL DEFAULT '',
    "actions" TEXT NOT NULL DEFAULT '',
    "tested_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "site_health_tests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "site_directory_sizes" (
    "id" TEXT NOT NULL,
    "directory" TEXT NOT NULL,
    "size" BIGINT NOT NULL DEFAULT 0,
    "debug" TEXT NOT NULL DEFAULT '',
    "measured_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "site_directory_sizes_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "url_details_cache_url_key" ON "url_details_cache"("url");

-- CreateIndex
CREATE UNIQUE INDEX "site_health_tests_test_key" ON "site_health_tests"("test");

-- CreateIndex
CREATE UNIQUE INDEX "site_directory_sizes_directory_key" ON "site_directory_sizes"("directory");
