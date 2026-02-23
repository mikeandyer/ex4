import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function UsersPage() {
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
        title="Users"
        buttonLabel="Add New User"
        buttonHref="/console/users/new"
      />

      <WPListTable
        statusFilters={[
          { label: "All", count: 1, active: true },
          { label: "Administrator", count: 1 },
        ]}
        columns={[
          {
            key: "username",
            label: "Username",
            sortable: true,
            primary: true,
          },
          { key: "name", label: "Name" },
          { key: "email", label: "Email", sortable: true },
          { key: "role", label: "Role" },
          { key: "posts", label: "Posts" },
        ]}
        rows={[
          {
            id: "1",
            cells: {
              username: "admin",
              name: "\u2014",
              email: "admin@example.com",
              role: "Administrator",
              posts: (
                <a
                  href="#"
                  className="text-[#2271b1] no-underline hover:underline"
                >
                  1
                </a>
              ),
            },
            actions: [
              { label: "Edit", href: "/console/users/1" },
              { label: "Delete", href: "#", className: "text-[#b32d2e]" },
              { label: "View", href: "#" },
              { label: "Send password reset", href: "#" },
            ],
          },
        ]}
        searchLabel="Search Users"
        bulkActions={[
          { value: "delete", label: "Delete" },
          {
            value: "send-password-reset",
            label: "Send password reset",
          },
        ]}
        totalItems={1}
      />
    </div>
  );
}
