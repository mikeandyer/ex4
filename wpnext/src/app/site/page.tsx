import { readFile } from "fs/promises";
import { join } from "path";
import Link from "next/link";
import CraftSiteRenderer from "./CraftSiteRenderer";

async function getPublishedCraftState(): Promise<string | null> {
  try {
    const raw = await readFile(
      join(process.cwd(), ".data", "craft-editor.json"),
      "utf-8"
    );
    const data = JSON.parse(raw);
    if (data.published && data.craftState) {
      return data.craftState;
    }
  } catch {
    // No published site yet
  }
  return null;
}

export const dynamic = "force-dynamic";

export default async function SitePage() {
  const craftState = await getPublishedCraftState();

  if (!craftState) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-[#f0f0f1]">
        <div className="text-center">
          <h1 className="text-[28px] font-normal text-[#1d2327] mb-4">
            No page published yet
          </h1>
          <p className="text-[14px] text-[#50575e] mb-6">
            Use the CraftJS Site Editor to build and publish your page.
          </p>
          <Link
            href="/console/appearance/craft-editor"
            className="inline-block bg-[#2271b1] text-white text-[14px] px-5 py-2.5 rounded no-underline hover:bg-[#135e96] transition-colors"
          >
            Open CraftJS Editor
          </Link>
        </div>
      </div>
    );
  }

  return <CraftSiteRenderer craftState={craftState} />;
}
