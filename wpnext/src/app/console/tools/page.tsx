import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function ToolsPage() {
  return (
    <div>
      <WPPageHeader title="Available Tools" />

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
        <div className="bg-white border border-[#c3c4c7] shadow-sm p-5 mb-5">
          <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-3">
            Categories and Tags Converter
          </h2>
          <p className="text-[13px] text-[#50575e] mb-3">
            If you want to convert your categories to tags (or vice versa), use
            the{" "}
            <a href="/console/tools/import" className="text-[#2271b1] no-underline hover:text-[#135e96]">
              Categories and Tags Converter
            </a>{" "}
            available from the Import screen.
          </p>
        </div>

        <div className="bg-white border border-[#c3c4c7] shadow-sm p-5">
          <h2 className="text-[14px] font-semibold text-[#1d2327] m-0 mb-3">
            About Tools
          </h2>
          <p className="text-[13px] text-[#50575e] mb-3">
            WordPress provides several tools to help you manage your site. The
            Import screen allows you to import content from other blogging
            platforms. The Export screen lets you download your content for use
            elsewhere or as a backup. Site Health gives you an overview of your
            site&apos;s configuration and any issues that need attention.
          </p>
          <p className="text-[13px] text-[#50575e]">
            The Privacy tools help you comply with data protection regulations by
            allowing users to request exports or erasure of their personal data.
          </p>
        </div>
      </div>
    </div>
  );
}
