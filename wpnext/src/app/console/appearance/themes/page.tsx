import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPCardGrid from "@/components/console/WPCardGrid";

const themes = [
  {
    id: "twenty-twenty-five",
    title: "Twenty Twenty-Five",
    active: true,
    description:
      "Twenty Twenty-Five emphasizes simplicity and adaptability. It offers flexible design options, supported by a suspended menu, social links, and all theme blocks.",
    actions: [{ label: "Customize", href: "/console/appearance/editor" }],
  },
  {
    id: "twenty-twenty-four",
    title: "Twenty Twenty-Four",
    description:
      "Twenty Twenty-Four is designed to be flexible, versatile and applicable to any website.",
  },
  {
    id: "twenty-twenty-three",
    title: "Twenty Twenty-Three",
    description:
      "Twenty Twenty-Three is designed to take advantage of the new design tools introduced in WordPress 6.1.",
  },
];

export default function ThemesPage() {
  return (
    <div>
      <WPPageHeader title="Themes" />
      <span className="inline-block ml-2 -mt-4 mb-2 text-[13px] text-[#50575e] bg-[#f0f0f1] px-2 py-0.5 rounded-full">
        3
      </span>

      <div className="my-4">
        <WPNotice variant="warning" dismissible>
          New theme activated. You can customize it from the{" "}
          <a
            href="/console/appearance/editor"
            className="text-[#2271b1] hover:text-[#135e96]"
          >
            Site Editor
          </a>
          .
        </WPNotice>
      </div>

      <WPCardGrid
        items={themes}
        searchPlaceholder="Search installed themes"
        showAddNew
        addNewLabel="Add Theme"
        addNewHref="/console/appearance/themes/install"
      />
    </div>
  );
}
