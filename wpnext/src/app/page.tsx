import { readFile } from "fs/promises";
import { join } from "path";
import Link from "next/link";

async function getPublishedSite() {
  try {
    const raw = await readFile(
      join(process.cwd(), ".data", "site-editor.json"),
      "utf-8"
    );
    const data = JSON.parse(raw);
    if (data.published && data.html) {
      return { html: data.html, css: data.css };
    }
  } catch {
    // No published site yet
  }
  return null;
}

export const dynamic = "force-dynamic";

export default async function Home() {
  const site = await getPublishedSite();

  // No published site yet — show a default landing page
  if (!site) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-[#f0f0f1]">
        <div className="text-center">
          <h1 className="text-[28px] font-normal text-[#1d2327] mb-4">
            Welcome to your site
          </h1>
          <p className="text-[14px] text-[#50575e] mb-6">
            No page has been published yet. Use the Site Editor to build your
            website.
          </p>
          <Link
            href="/console/appearance/editor"
            className="inline-block bg-[#2271b1] text-white text-[14px] px-5 py-2.5 rounded no-underline hover:bg-[#135e96] transition-colors"
          >
            Open Site Editor
          </Link>
        </div>
      </div>
    );
  }

  // Render the published page
  return (
    <>
      {site.css && <style dangerouslySetInnerHTML={{ __html: site.css }} />}
      <div dangerouslySetInnerHTML={{ __html: site.html }} />
    </>
  );
}
