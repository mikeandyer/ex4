import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function ExportPage() {
  return (
    <div>
      <WPPageHeader title="Export" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>WordPress 6.9.1 is available!</strong>{" "}
          <a href="/console/updates" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            Please update now
          </a>
          .
        </p>
      </WPNotice>

      <div className="mt-5 max-w-[800px]">
        <p className="text-[13px] text-[#50575e] mb-4">
          When you click the button below WordPress will create an XML file for
          you to save to your computer. This format, which is called WordPress
          eXtended RSS or WXR, will contain your posts, pages, comments, custom
          fields, categories, and tags.
        </p>
        <p className="text-[13px] text-[#50575e] mb-5">
          Once you&apos;ve saved the download file, you can use the Import
          function in another WordPress installation to import the content from
          this site.
        </p>

        <div className="bg-white border border-[#c3c4c7] shadow-sm p-5">
          <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-4">
            Choose what to export
          </h2>

          <div className="flex flex-col gap-3 mb-5">
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input
                type="radio"
                name="export_type"
                value="all"
                defaultChecked
                className="accent-[#2271b1]"
              />
              All content
            </label>
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input
                type="radio"
                name="export_type"
                value="posts"
                className="accent-[#2271b1]"
              />
              Posts
            </label>
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input
                type="radio"
                name="export_type"
                value="pages"
                className="accent-[#2271b1]"
              />
              Pages
            </label>
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input
                type="radio"
                name="export_type"
                value="media"
                className="accent-[#2271b1]"
              />
              Media
            </label>
          </div>

          <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
            Download Export File
          </button>
        </div>
      </div>
    </div>
  );
}
