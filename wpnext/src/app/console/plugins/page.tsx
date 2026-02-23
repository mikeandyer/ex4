import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function PluginsPage() {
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
        title="Plugins"
        buttonLabel="Add New Plugin"
        buttonHref="/console/plugins/new"
      />

      <WPListTable
        statusFilters={[
          { label: "All", count: 2, active: true },
          { label: "Active", count: 0 },
          { label: "Inactive", count: 2 },
          { label: "Auto-updates Enabled", count: 0 },
        ]}
        columns={[
          { key: "plugin", label: "Plugin", primary: true },
          { key: "description", label: "Description" },
        ]}
        rows={[
          {
            id: "akismet",
            cells: {
              plugin: "Akismet Anti-spam: Spam Protection",
              description: (
                <div>
                  <p className="m-0 text-[13px] text-[#50575e]">
                    Used by millions, Akismet is quite possibly the best way in
                    the world to protect your blog from spam. Akismet Anti-spam
                    keeps your site protected even while you sleep.
                  </p>
                  <div className="mt-2 text-[12px] text-[#787c82]">
                    Version 5.3.3 | By{" "}
                    <a href="#" className="text-[#2271b1]">
                      Automattic
                    </a>{" "}
                    |{" "}
                    <a href="#" className="text-[#2271b1]">
                      Visit plugin site
                    </a>
                  </div>
                </div>
              ),
            },
            actions: [
              { label: "Activate", href: "#" },
              { label: "Delete", href: "#", className: "text-[#b32d2e]" },
            ],
          },
          {
            id: "hello-dolly",
            cells: {
              plugin: "Hello Dolly",
              description: (
                <div>
                  <p className="m-0 text-[13px] text-[#50575e]">
                    This is not just a plugin, it symbolizes the hope and
                    enthusiasm of an entire generation summed up in two words
                    sung most famously by Louis Armstrong: Hello, Dolly.
                  </p>
                  <div className="mt-2 text-[12px] text-[#787c82]">
                    Version 1.7.2 | By{" "}
                    <a href="#" className="text-[#2271b1]">
                      Matt Mullenweg
                    </a>{" "}
                    |{" "}
                    <a href="#" className="text-[#2271b1]">
                      Visit plugin site
                    </a>
                  </div>
                </div>
              ),
            },
            actions: [
              { label: "Activate", href: "#" },
              { label: "Delete", href: "#", className: "text-[#b32d2e]" },
            ],
          },
        ]}
        searchLabel="Search Installed Plugins"
        bulkActions={[
          { value: "activate", label: "Activate" },
          { value: "deactivate", label: "Deactivate" },
          { value: "delete", label: "Delete" },
          { value: "enable-auto-update", label: "Enable Auto-updates" },
          { value: "disable-auto-update", label: "Disable Auto-updates" },
        ]}
        totalItems={2}
      />
    </div>
  );
}
