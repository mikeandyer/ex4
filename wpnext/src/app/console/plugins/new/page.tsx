import WPPageHeader from "@/components/console/WPPageHeader";
import WPCardGrid from "@/components/console/WPCardGrid";

const plugins = [
  {
    id: "akismet",
    title: "Akismet Anti-spam: Spam Protection",
    description:
      "Used by millions, Akismet is quite possibly the best way in the world to protect your blog from spam.",
    actions: [{ label: "Install Now", href: "#" }],
  },
  {
    id: "jetpack",
    title: "Jetpack",
    description:
      "Security, performance, and marketing tools made by WordPress experts. Jetpack keeps your site protected and fast.",
    actions: [{ label: "Install Now", href: "#" }],
  },
  {
    id: "woocommerce",
    title: "WooCommerce",
    description:
      "WooCommerce is the world's most popular open-source eCommerce solution for WordPress.",
    actions: [{ label: "Install Now", href: "#" }],
  },
];

export default function AddPluginsPage() {
  return (
    <div>
      <WPPageHeader title="Add Plugins" />

      {/* Prominent search bar */}
      <div className="my-4">
        <div className="flex items-center gap-2">
          <label
            htmlFor="plugin-search"
            className="text-[13px] font-semibold text-[#1d2327] whitespace-nowrap"
          >
            Search Plugins:
          </label>
          <input
            type="search"
            id="plugin-search"
            placeholder="Search plugins..."
            className="border border-[#8c8f94] rounded-sm px-3 py-1.5 text-[13px] w-[360px] max-w-full outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] transition-colors"
          />
        </div>
      </div>

      <WPCardGrid
        items={plugins}
        searchPlaceholder="Search plugins..."
        showAddNew={false}
      />
    </div>
  );
}
