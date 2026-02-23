import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function PagesPage() {
  return (
    <div>
      <WPNotice variant="warning" dismissible>
        <strong>WordPress 6.7.1</strong> is available!{" "}
        <a href="#" className="text-[#2271b1] underline">
          Please update now
        </a>
        .
      </WPNotice>

      <WPPageHeader
        title="Pages"
        buttonLabel="Add New Page"
        buttonHref="/console/pages/new"
      />

      <WPListTable
        statusFilters={[
          { label: "All", count: 2, active: true },
          { label: "Published", count: 2 },
        ]}
        columns={[
          { key: "title", label: "Title", sortable: true, primary: true },
          { key: "author", label: "Author" },
          { key: "date", label: "Date", sortable: true },
        ]}
        rows={[
          {
            id: "1",
            cells: {
              title: "Sample Page",
              author: "admin",
              date: (
                <span>
                  Published
                  <br />
                  2026/02/22
                </span>
              ),
            },
            actions: [
              { label: "Edit", href: "/console/pages/1" },
              { label: "Quick Edit", href: "#" },
              { label: "Trash", href: "#", className: "text-[#b32d2e]" },
              { label: "View", href: "#" },
            ],
          },
          {
            id: "2",
            cells: {
              title: (
                <span>
                  Privacy Policy{" "}
                  <span className="font-normal text-[#50575e]">
                    &mdash; Draft
                  </span>
                </span>
              ),
              author: "admin",
              date: (
                <span>
                  Last Modified
                  <br />
                  2026/02/22
                </span>
              ),
            },
            actions: [
              { label: "Edit", href: "/console/pages/2" },
              { label: "Quick Edit", href: "#" },
              { label: "Trash", href: "#", className: "text-[#b32d2e]" },
              { label: "Preview", href: "#" },
            ],
          },
        ]}
        extraFilters={[{ options: [], defaultLabel: "All dates" }]}
        searchLabel="Search Pages"
        bulkActions={[{ value: "trash", label: "Move to Trash" }]}
        totalItems={2}
      />
    </div>
  );
}
