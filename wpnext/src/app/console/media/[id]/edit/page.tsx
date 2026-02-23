import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function EditMediaPage() {
  return (
    <div>
      <WPPageHeader title="Edit Media" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>WordPress 6.9.1 is available!</strong>{" "}
          <a href="/console/updates" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            Please update now
          </a>
          .
        </p>
      </WPNotice>

      <div className="mt-5 flex gap-6 flex-wrap">
        {/* Left side: Image placeholder */}
        <div className="flex-1 min-w-[300px]">
          <div className="bg-[#dcdcde] w-full aspect-[4/3] rounded flex items-center justify-center">
            <span className="text-[#50575e] text-[14px]">Image Preview</span>
          </div>
        </div>

        {/* Right side: Form fields */}
        <div className="flex-1 min-w-[300px]">
          <div className="bg-white border border-[#c3c4c7] shadow-sm p-5">
            <div className="mb-4">
              <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                Alternative Text
              </label>
              <input
                type="text"
                className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
              />
              <p className="text-[12px] text-[#50575e] mt-1">
                Describe the purpose of the image. Leave empty if the image is purely decorative.
              </p>
            </div>

            <div className="mb-4">
              <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                Caption
              </label>
              <textarea
                rows={3}
                className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none resize-vertical"
              />
            </div>

            <div className="mb-4">
              <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                Description
              </label>
              <textarea
                rows={5}
                className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none resize-vertical"
              />
            </div>

            <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
              Update
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
