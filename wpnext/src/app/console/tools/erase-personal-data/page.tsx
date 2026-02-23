import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function ErasePersonalDataPage() {
  return (
    <div>
      <WPPageHeader title="Erase Personal Data" />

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
        <p className="text-[13px] text-[#50575e] mb-5">
          This tool helps site owners comply with local laws and regulations by
          erasing known data for a given user. Send the user an erasure request
          and they will receive an email with a link to confirm the request.
          After confirming, the admin can erase the user&apos;s personal data.
          Erasure requests are automatically accepted after 3 days if not
          confirmed.
        </p>

        {/* Request form */}
        <div className="bg-white border border-[#c3c4c7] shadow-sm p-5 mb-5">
          <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-3">
            Add Data Erasure Request
          </h2>
          <div className="flex items-end gap-3 flex-wrap">
            <div className="flex-1 min-w-[250px]">
              <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                Username or email address
              </label>
              <input
                type="text"
                className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
                placeholder="user@example.com"
              />
            </div>
            <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors whitespace-nowrap">
              Send Request
            </button>
          </div>
        </div>

        {/* Pending requests table */}
        <div className="bg-white border border-[#c3c4c7] shadow-sm">
          <table className="w-full text-[13px] border-collapse">
            <thead>
              <tr className="bg-[#f6f7f7]">
                <th className="text-left px-3 py-2 text-[#1d2327] font-semibold border-b border-[#c3c4c7]">
                  Requester
                </th>
                <th className="text-left px-3 py-2 text-[#1d2327] font-semibold border-b border-[#c3c4c7]">
                  Status
                </th>
                <th className="text-left px-3 py-2 text-[#1d2327] font-semibold border-b border-[#c3c4c7]">
                  Next Steps
                </th>
                <th className="text-left px-3 py-2 text-[#1d2327] font-semibold border-b border-[#c3c4c7]">
                  Created
                </th>
                <th className="text-left px-3 py-2 text-[#1d2327] font-semibold border-b border-[#c3c4c7]">
                  Actions
                </th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td
                  colSpan={5}
                  className="px-3 py-6 text-center text-[#50575e]"
                >
                  No data erasure requests found.
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
