import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function UploadNewMediaPage() {
  return (
    <div>
      <WPPageHeader title="Upload New Media" />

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
        <div className="border-2 border-dashed border-[#c3c4c7] rounded p-16 text-center bg-white">
          <p className="text-[20px] text-[#50575e] font-normal m-0 mb-2">
            Drop files to upload
          </p>
          <p className="text-[14px] text-[#a7aaad] m-0 mb-4">or</p>
          <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
            Select Files
          </button>
        </div>
        <p className="text-[13px] text-[#50575e] mt-3">
          Maximum upload file size: 64 MB.
        </p>
      </div>
    </div>
  );
}
