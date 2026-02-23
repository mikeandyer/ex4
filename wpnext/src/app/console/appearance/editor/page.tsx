"use client";

import dynamic from "next/dynamic";

// Dynamic import with SSR disabled — GrapeJS requires browser DOM
const GrapeJSEditor = dynamic(
  () => import("@/components/console/GrapeJSEditor"),
  { ssr: false }
);

export default function SiteEditorPage() {
  return (
    <div className="fixed inset-0 z-[99999] bg-[#1e1e1e]">
      <GrapeJSEditor />
    </div>
  );
}
