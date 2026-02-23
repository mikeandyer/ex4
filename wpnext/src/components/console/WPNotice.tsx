"use client";

import { useState } from "react";

const variantBorderColors = {
  info: "border-l-[#72aee6]",
  warning: "border-l-[#dba617]",
  success: "border-l-[#00a32a]",
  error: "border-l-[#d63638]",
} as const;

interface WPNoticeProps {
  variant: "info" | "warning" | "success" | "error";
  children: React.ReactNode;
  dismissible?: boolean;
}

export default function WPNotice({
  variant,
  children,
  dismissible = false,
}: WPNoticeProps) {
  const [dismissed, setDismissed] = useState(false);

  if (dismissed) {
    return null;
  }

  return (
    <div
      className={`relative bg-white border border-[#c3c4c7] border-l-4 ${variantBorderColors[variant]} p-3 pr-9 shadow-sm`}
    >
      <div className="text-[13px] text-[#1d2327] leading-[1.4]">
        {children}
      </div>
      {dismissible && (
        <button
          type="button"
          onClick={() => setDismissed(true)}
          className="absolute top-0 right-0 p-3 text-[#787c82] hover:text-[#d63638] bg-transparent border-none cursor-pointer text-base leading-none"
          aria-label="Dismiss this notice"
        >
          &#x2715;
        </button>
      )}
    </div>
  );
}
