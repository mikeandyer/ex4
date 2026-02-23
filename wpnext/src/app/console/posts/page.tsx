import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function PostsPage() {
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
        title="Posts"
        buttonLabel="Add New Post"
        buttonHref="/console/posts/new"
      />

      <WPListTable
        statusFilters={[
          { label: "All", count: 1, active: true },
          { label: "Published", count: 1 },
        ]}
        columns={[
          { key: "title", label: "Title", sortable: true, primary: true },
          { key: "author", label: "Author" },
          { key: "categories", label: "Categories" },
          { key: "tags", label: "Tags" },
          { key: "comments", label: "\uD83D\uDCAC", width: "40px" },
          { key: "date", label: "Date", sortable: true },
        ]}
        rows={[
          {
            id: "1",
            cells: {
              title: "Hello world!",
              author: "admin",
              categories: "Uncategorized",
              tags: "\u2014",
              comments: "1",
              date: (
                <span>
                  Published
                  <br />
                  2026/02/22
                </span>
              ),
            },
            actions: [
              { label: "Edit", href: "/console/posts/1" },
              { label: "Quick Edit", href: "#" },
              { label: "Trash", href: "#", className: "text-[#b32d2e]" },
              { label: "View", href: "#" },
            ],
          },
        ]}
        extraFilters={[
          { options: [], defaultLabel: "All dates" },
          {
            options: [
              { value: "uncategorized", label: "Uncategorized" },
            ],
            defaultLabel: "All Categories",
          },
        ]}
        searchLabel="Search Posts"
        bulkActions={[{ value: "trash", label: "Move to Trash" }]}
        totalItems={1}
      />
    </div>
  );
}
