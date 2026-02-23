import Link from "next/link";

interface WPPageHeaderProps {
  title: string;
  buttonLabel?: string;
  buttonHref?: string;
}

export default function WPPageHeader({
  title,
  buttonLabel,
  buttonHref,
}: WPPageHeaderProps) {
  return (
    <div className="flex items-center gap-2 flex-wrap">
      <h1 className="text-[23px] font-normal text-[#1d2327] leading-[1.3] py-2.5">
        {title}
      </h1>
      {buttonLabel && buttonHref && (
        <Link
          href={buttonHref}
          className="bg-[#2271b1] text-white text-[13px] px-2.5 py-0.5 rounded-sm border border-[#2271b1] hover:bg-[#135e96] transition-colors no-underline"
        >
          {buttonLabel}
        </Link>
      )}
    </div>
  );
}
