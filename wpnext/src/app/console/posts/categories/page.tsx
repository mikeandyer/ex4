"use client";

import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function CategoriesPage() {
  return (
    <div>
      <WPNotice variant="warning" dismissible>
        <strong>WordPress 6.7.1</strong> is available!{" "}
        <a href="#" className="text-[#2271b1] underline">
          Please update now
        </a>
        .
      </WPNotice>

      <WPPageHeader title="Categories" />

      <div className="mt-4 flex gap-6">
        {/* Left side: Add New Category form */}
        <div className="w-[35%] shrink-0">
          <h2 className="mb-4 text-[14px] font-semibold text-[#1d2327]">
            Add New Category
          </h2>

          <div className="space-y-4">
            <div>
              <label
                htmlFor="cat-name"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Name
              </label>
              <input
                id="cat-name"
                type="text"
                className="h-7 w-full rounded-sm border border-[#8c8f94] bg-white px-2 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
              />
              <p className="mt-0.5 text-[12px] text-[#646970]">
                The name is how it appears on your site.
              </p>
            </div>

            <div>
              <label
                htmlFor="cat-slug"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Slug
              </label>
              <input
                id="cat-slug"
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
                htmlFor="cat-parent"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Parent Category
              </label>
              <select
                id="cat-parent"
                className="h-7 w-full rounded-sm border border-[#8c8f94] bg-white px-1 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
                defaultValue=""
              >
                <option value="">None</option>
                <option value="uncategorized">Uncategorized</option>
              </select>
              <p className="mt-0.5 text-[12px] text-[#646970]">
                Categories, unlike tags, can have a hierarchy. You might have a
                Jazz category, and under that have children categories for Bebop
                and Big Band. Totally optional.
              </p>
            </div>

            <div>
              <label
                htmlFor="cat-description"
                className="mb-1 block text-[13px] font-semibold text-[#1d2327]"
              >
                Description
              </label>
              <textarea
                id="cat-description"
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
              Add New Category
            </button>
          </div>
        </div>

        {/* Right side: Categories list table */}
        <div className="w-[65%]">
          <WPListTable
            columns={[
              { key: "name", label: "Name", sortable: true, primary: true },
              { key: "description", label: "Description" },
              { key: "slug", label: "Slug" },
              { key: "count", label: "Count", sortable: true },
            ]}
            rows={[
              {
                id: "1",
                cells: {
                  name: "Uncategorized",
                  description: "\u2014",
                  slug: "uncategorized",
                  count: (
                    <a
                      href="#"
                      className="text-[#2271b1] no-underline hover:underline"
                    >
                      1
                    </a>
                  ),
                },
                actions: [
                  { label: "Edit", href: "#" },
                  { label: "Quick Edit", href: "#" },
                  {
                    label: "Delete",
                    href: "#",
                    className: "text-[#b32d2e]",
                  },
                  { label: "View", href: "#" },
                ],
              },
            ]}
            searchLabel="Search Categories"
            bulkActions={[{ value: "delete", label: "Delete" }]}
            totalItems={1}
          />
        </div>
      </div>
    </div>
  );
}
