"use client";

import dynamic from "next/dynamic";

const CraftEditor = dynamic(
  () => import("@/components/craft-editor/CraftEditor"),
  { ssr: false }
);

export default function CraftEditorPage() {
  return (
    <div className="fixed inset-0 z-[99999] bg-gray-50">
      <CraftEditor />
    </div>
  );
}
