import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

const importers = [
  {
    name: "Blogger",
    description:
      "Import posts, comments, and users from a Blogger blog.",
    action: "Install Now",
  },
  {
    name: "LiveJournal",
    description:
      "Import posts from LiveJournal using their API.",
    action: "Install Now",
  },
  {
    name: "Movable Type and TypePad",
    description:
      "Import posts and comments from a Movable Type or TypePad blog.",
    action: "Install Now",
  },
  {
    name: "RSS",
    description:
      "Import posts from an RSS feed.",
    action: "Install Now",
  },
  {
    name: "Tumblr",
    description:
      "Import posts and media from Tumblr using their API.",
    action: "Install Now",
  },
  {
    name: "WordPress",
    description:
      "Import posts, pages, comments, custom fields, categories, and tags from a WordPress export file.",
    action: "Install Now",
  },
];

export default function ImportPage() {
  return (
    <div>
      <WPPageHeader title="Import" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>WordPress 6.9.1 is available!</strong>{" "}
          <a href="/console/updates" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            Please update now
          </a>
          .
        </p>
      </WPNotice>

      <div className="mt-5">
        <p className="text-[13px] text-[#50575e] mb-4">
          If you have posts or comments in another system, WordPress can import
          those into this site. To get started, choose a system to import from
          below:
        </p>

        <div className="bg-white border border-[#c3c4c7] shadow-sm">
          {importers.map((importer, idx) => (
            <div
              key={importer.name}
              className={`flex items-start justify-between px-4 py-3 ${
                idx < importers.length - 1 ? "border-b border-[#c3c4c7]" : ""
              }`}
            >
              <div className="flex-1">
                <h3 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-1">
                  {importer.name}
                </h3>
                <p className="text-[13px] text-[#50575e] m-0">
                  {importer.description}
                </p>
              </div>
              <a
                href="#"
                className="text-[13px] text-[#2271b1] no-underline hover:text-[#135e96] shrink-0 ml-4 mt-0.5"
              >
                {importer.action}
              </a>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
