import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function CommentsPage() {
  return (
    <div>
      <WPNotice variant="warning" dismissible>
        <strong>WordPress 6.7.1</strong> is available!{" "}
        <a href="#" className="text-[#2271b1] underline">
          Please update now
        </a>
        .
      </WPNotice>

      <WPPageHeader title="Comments" />

      <WPListTable
        statusFilters={[
          { label: "All", count: 1, active: true },
          { label: "Mine", count: 0 },
          { label: "Pending", count: 0 },
          { label: "Approved", count: 1 },
          { label: "Spam", count: 0 },
          { label: "Trash", count: 0 },
        ]}
        columns={[
          { key: "author", label: "Author", primary: true },
          { key: "comment", label: "Comment" },
          { key: "inResponseTo", label: "In Response To" },
          { key: "submittedOn", label: "Submitted On" },
        ]}
        rows={[
          {
            id: "1",
            cells: {
              author: (
                <div>
                  <strong>A WordPress Commenter</strong>
                  <br />
                  <a
                    href="https://wordpress.org/"
                    className="text-[#2271b1] no-underline hover:underline"
                  >
                    https://wordpress.org/
                  </a>
                </div>
              ),
              comment: (
                <span>
                  Hi, this is a comment. To get started with moderating,
                  editing, and deleting comments, please visit the Comments
                  screen in the dashboard. Commenter avatars come from{" "}
                  <a
                    href="https://en.gravatar.com/"
                    className="text-[#2271b1]"
                  >
                    Gravatar
                  </a>
                  .
                </span>
              ),
              inResponseTo: (
                <a
                  href="#"
                  className="text-[#2271b1] no-underline hover:underline"
                >
                  Hello world!
                </a>
              ),
              submittedOn: "2026/02/22 at 12:00 am",
            },
            actions: [
              { label: "Approve", href: "#" },
              { label: "Reply", href: "#" },
              { label: "Quick Edit", href: "#" },
              { label: "Edit", href: "/console/comments/1" },
              { label: "Spam", href: "#", className: "text-[#b32d2e]" },
              { label: "Trash", href: "#", className: "text-[#b32d2e]" },
            ],
          },
        ]}
        searchLabel="Search Comments"
        bulkActions={[
          { value: "unapprove", label: "Unapprove" },
          { value: "approve", label: "Approve" },
          { value: "spam", label: "Mark as spam" },
          { value: "trash", label: "Move to Trash" },
        ]}
        totalItems={1}
      />
    </div>
  );
}
