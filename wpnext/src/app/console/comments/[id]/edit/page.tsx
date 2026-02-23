import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function EditCommentPage() {
  return (
    <div>
      <WPPageHeader title="Edit Comment" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>WordPress 6.9.1 is available!</strong>{" "}
          <a href="/console/updates" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            Please update now
          </a>
          .
        </p>
      </WPNotice>

      <div className="mt-5 bg-white border border-[#c3c4c7] shadow-sm p-5 max-w-[800px]">
        <div className="mb-4">
          <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
            Author Name
          </label>
          <input
            type="text"
            className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
          />
        </div>

        <div className="mb-4">
          <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
            Author Email
          </label>
          <input
            type="email"
            className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
          />
        </div>

        <div className="mb-4">
          <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
            Author URL
          </label>
          <input
            type="url"
            className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
          />
        </div>

        <div className="mb-4">
          <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
            Comment
          </label>
          <textarea
            rows={8}
            className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none resize-vertical"
          />
        </div>

        <div className="mb-5">
          <label className="block text-[13px] font-semibold text-[#1d2327] mb-2">
            Status
          </label>
          <div className="flex flex-col gap-2">
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input type="radio" name="status" value="approved" defaultChecked className="accent-[#2271b1]" />
              Approved
            </label>
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input type="radio" name="status" value="pending" className="accent-[#2271b1]" />
              Pending
            </label>
            <label className="flex items-center gap-2 text-[13px] text-[#1d2327] cursor-pointer">
              <input type="radio" name="status" value="spam" className="accent-[#2271b1]" />
              Spam
            </label>
          </div>
        </div>

        <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
          Update
        </button>
      </div>
    </div>
  );
}
