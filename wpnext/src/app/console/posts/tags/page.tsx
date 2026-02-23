"use client";

import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function TagsPage() {
  return (
    <div>
      <WPNotice variant="warning" dismissible>
        <strong>WordPress 6.7.1</strong> is available!{" "}
        <a href="#" className="text-[#2271b1] underline">
          Please update now
        </a>
        .
      </WPNotice>

      <WPPageHeader title="Tags" />

      <div className="mt-4 flex gap-6">
        {/* Left side: Add New Tag form */}
        <div className="w-[35%] shrink-0">
          <h2 className="mb-4 text-[14px] font-semibold text-[#1d2327]">
            Add New Tag
          </h2>

          <div className="space-y-4">
            <div>
              <label
                htmlFor="tag-name"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Name
              </label>
              <input
                id="tag-name"
                type="text"
                className="h-7 w-full rounded-sm border border-[#8c8f94] bg-white px-2 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
              />
              <p className="mt-0.5 text-[12px] text-[#646970]">
                The name is how it appears on your site.
              </p>
            </div>

            <div>
              <label
                htmlFor="tag-slug"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Slug
              </label>
              <input
                id="tag-slug"
                type="text"
                className="h-7 w-full rounded-sm border border-[#8c8f94] bg-white px-2 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
              />
              <p className="mt-0.5 text-[12px] text-[#646970]">
                The &ldquo;slug&rdquo; is the URL-friendly version of the name.
                It is usually all lowercase and contains only letters, numbers,
                and hyphens.
              </p>
            </div>

            <div>
              <label
                htmlFor="tag-description"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Description
              </label>
              <textarea
                id="tag-description"
                rows={5}
                className="w-full resize-vertical rounded-sm border border-[#8c8f94] bg-white px-2 py-1 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
              />
              <p className="mt-0.5 text-[12px] text-[#646970]">
                The description is not prominent by default; however, some
                themes may show it.
              </p>
            </div>

            <button
              type="button"
              className="h-8 cursor-pointer rounded-sm border border-[#2271b1] bg-[#2271b1] px-3 text-[13px] text-white transition-colors hover:border-[#135e96] hover:bg-[#135e96]"
            >
              Add New Tag
            </button>
          </div>
        </div>

        {/* Right side: Tags list table */}
        <div className="w-[65%]">
          <WPListTable
            columns={[
              { key: "name", label: "Name", sortable: true, primary: true },
              { key: "description", label: "Description" },
              { key: "slug", label: "Slug" },
              { key: "count", label: "Count", sortable: true },
            ]}
            rows={[]}
            searchLabel="Search Tags"
            bulkActions={[{ value: "delete", label: "Delete" }]}
            totalItems={0}
          />
        </div>
      </div>
    </div>
  );
}
