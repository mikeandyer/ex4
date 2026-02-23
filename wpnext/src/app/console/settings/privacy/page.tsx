import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function PrivacySettingsPage() {
  return (
    <div>
      <WPPageHeader title="Privacy Settings" />

      <WPNotice variant="warning" dismissible>
        Privacy policy page updated successfully.
      </WPNotice>

      <div className="mt-4 max-w-[800px]">
        <p className="text-[14px] text-[#1d2327] leading-[1.6] mb-4">
          As a website owner, you may need to follow national or international
          privacy laws. For example, you may need to create and display a Privacy
          Policy.
        </p>

        <p className="text-[14px] text-[#1d2327] leading-[1.6] mb-4">
          If you already have a Privacy Policy page, please select it below. If
          not, please create one.
        </p>

        <p className="text-[14px] text-[#1d2327] leading-[1.6] mb-4">
          The new page will include help and suggestions for your Privacy Policy.
          However, it is your responsibility to use those resources correctly, to
          provide the information that your Privacy Policy requires, and to keep
          that information current and accurate.
        </p>

        <p className="text-[14px] text-[#1d2327] leading-[1.6] mb-4">
          After your Privacy Policy page is set, it will be displayed as a link
          from your login and registration pages. It will also appear in the
          Privacy Policy guide in the admin bar.
        </p>

        <h2 className="text-[23px] font-normal text-[#1d2327] leading-[1.3] pb-2 mt-6">
          Select a Privacy Policy page
        </h2>

        <div className="flex items-center gap-3 mb-6">
          <select
            id="page_for_privacy_policy"
            name="page_for_privacy_policy"
            className="border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]"
            defaultValue="0"
          >
            <option value="0">— Select —</option>
            <option value="3">Privacy Policy</option>
            <option value="2">Sample Page</option>
          </select>

          <button
            type="button"
            className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96]"
          >
            Use This Page
          </button>
        </div>

        <h2 className="text-[23px] font-normal text-[#1d2327] leading-[1.3] pb-2 mt-6">
          Create a new Privacy Policy Page
        </h2>

        <p className="text-[14px] text-[#1d2327] leading-[1.6] mb-4">
          If you don&apos;t have an existing Privacy Policy page, you can create
          one here. The new page will include suggested content from plugins and
          your theme that you can edit and adapt for your site.
        </p>

        <button
          type="button"
          className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96]"
        >
          Create a New Page
        </button>
      </div>
    </div>
  );
}
