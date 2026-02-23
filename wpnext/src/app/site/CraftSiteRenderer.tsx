"use client";

import dynamic from "next/dynamic";

const CraftRenderer = dynamic(
  () => import("@/components/craft-editor/CraftRenderer"),
  { ssr: false }
);

export default function CraftSiteRenderer({ craftState }: { craftState: string }) {
  return (
    <div style={{ fontFamily: "Inter, system-ui, sans-serif" }}>
      <CraftRenderer craftState={craftState} />
    </div>
  );
}
