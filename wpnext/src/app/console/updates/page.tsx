import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function UpdatesPage() {
  return (
    <div>
      <WPPageHeader title="WordPress Updates" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>Important:</strong> Before updating, please{" "}
          <a href="#" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            back up your database and files
          </a>
          .
        </p>
      </WPNotice>

      <div className="mt-4">
        <p className="text-[13px] text-[#50575e] mb-4">
          Current version: <strong>6.9</strong>
        </p>
      </div>

      {/* WordPress core update */}
      <div className="bg-white border border-[#c3c4c7] shadow-sm p-5 mb-5">
        <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-3">
          An updated version of WordPress is available.
        </h2>
        <p className="text-[13px] text-[#50575e] mb-4">
          You can update to WordPress 6.9.1 automatically:
        </p>
        <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
          Update to version 6.9.1
        </button>
      </div>

      {/* Plugins section */}
      <div className="mb-5">
        <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-2">
          Plugins
        </h2>
        <p className="text-[13px] text-[#50575e]">
          Your plugins are all up to date.
        </p>
      </div>

      {/* Themes section */}
      <div className="mb-5">
        <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-2">
          Themes
        </h2>
        <p className="text-[13px] text-[#50575e]">
          Your themes are all up to date.
        </p>
      </div>
    </div>
  );
}
