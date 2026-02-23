"use client";

import { useEffect, useRef, useCallback, useState } from "react";

const DEFAULT_CONTENT = `
  <div style="padding: 40px; font-family: Inter, sans-serif;">
    <header style="text-align: center; padding: 60px 20px; background: #2271b1; color: white; border-radius: 8px; margin-bottom: 30px;">
      <h1 style="font-size: 2.5rem; margin: 0 0 10px 0; font-weight: 600;">My Website</h1>
      <p style="font-size: 1.1rem; margin: 0; opacity: 0.9;">Drag and drop to build your site</p>
    </header>
    <section style="display: flex; gap: 20px; margin-bottom: 30px;">
      <div style="flex: 1; padding: 30px; background: white; border: 1px solid #e0e0e0; border-radius: 8px; text-align: center;">
        <h3 style="margin: 0 0 10px 0;">Feature One</h3>
        <p style="color: #666; margin: 0;">Describe your first feature here.</p>
      </div>
      <div style="flex: 1; padding: 30px; background: white; border: 1px solid #e0e0e0; border-radius: 8px; text-align: center;">
        <h3 style="margin: 0 0 10px 0;">Feature Two</h3>
        <p style="color: #666; margin: 0;">Describe your second feature here.</p>
      </div>
      <div style="flex: 1; padding: 30px; background: white; border: 1px solid #e0e0e0; border-radius: 8px; text-align: center;">
        <h3 style="margin: 0 0 10px 0;">Feature Three</h3>
        <p style="color: #666; margin: 0;">Describe your third feature here.</p>
      </div>
    </section>
    <footer style="text-align: center; padding: 20px; color: #999; font-size: 0.9rem;">
      <p>&copy; 2026 My Website. All rights reserved.</p>
    </footer>
  </div>
`;

export default function GrapeJSEditor() {
  const editorRef = useRef<HTMLDivElement>(null);
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const editorInstanceRef = useRef<any>(null);
  const [status, setStatus] = useState<string>("");

  const saveToApi = useCallback(async (published: boolean) => {
    const editor = editorInstanceRef.current;
    if (!editor) return;

    const html = editor.getHtml();
    const css = editor.getCss();
    const gjsData = JSON.stringify(editor.getProjectData());

    setStatus(published ? "Publishing..." : "Saving...");

    try {
      const res = await fetch("/api/site-editor", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ html, css, gjsData, published }),
      });

      if (!res.ok) throw new Error("Save failed");

      setStatus(published ? "Published!" : "Saved!");
      setTimeout(() => setStatus(""), 2000);
    } catch {
      setStatus("Error saving");
      setTimeout(() => setStatus(""), 3000);
    }
  }, []);

  useEffect(() => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    let editor: any;

    async function initEditor() {
      const grapesjs = (await import("grapesjs")).default;
      const grapesjsPresetWebpage = (
        await import("grapesjs-preset-webpage")
      ).default;

      await import("grapesjs/dist/css/grapes.min.css");

      // Load previously saved content
      let savedData: { gjsData?: string; html?: string } | null = null;
      try {
        const res = await fetch("/api/site-editor");
        if (res.ok) {
          savedData = await res.json();
        }
      } catch {
        // No saved data, use defaults
      }

      editor = grapesjs.init({
        container: editorRef.current!,
        height: "100%",
        width: "auto",
        fromElement: false,
        storageManager: false,
        plugins: [grapesjsPresetWebpage],
        pluginsOpts: {
          [grapesjsPresetWebpage as unknown as string]: {
            blocksBasicOpts: { flexGrid: true },
            navbarOpts: false,
            countdownOpts: false,
          },
        },
        canvas: {
          styles: [
            "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap",
          ],
        },
        // Use saved content or default template
        components: savedData?.gjsData ? undefined : DEFAULT_CONTENT,
      });

      // If we have saved GrapeJS project data, load it (preserves full editor state)
      if (savedData?.gjsData) {
        try {
          editor.loadProjectData(JSON.parse(savedData.gjsData));
        } catch {
          // Fall back to saved HTML if project data fails
          if (savedData.html) {
            editor.setComponents(savedData.html);
          }
        }
      }

      editorInstanceRef.current = editor;
    }

    initEditor();

    return () => {
      if (editor) {
        editor.destroy();
      }
    };
  }, []);

  return (
    <div className="flex flex-col h-full w-full [&_.gjs-one-bg]:!bg-[#1e1e1e] [&_.gjs-two-color]:!text-[#ddd] [&_.gjs-three-bg]:!bg-[#2271b1] [&_.gjs-four-color]:!text-[#2271b1] [&_.gjs-pn-btn.gjs-pn-active]:!text-[#2271b1]">
      {/* Save/Publish bar */}
      <div className="flex items-center justify-between px-4 py-2 bg-[#1e1e1e] border-b border-[#333] shrink-0 z-10">
        <div className="flex items-center gap-3">
          <a
            href="/console/appearance/themes"
            className="text-[13px] text-[#aaa] hover:text-white no-underline"
          >
            &larr; Back to admin
          </a>
          {status && (
            <span className={`text-[12px] px-2 py-0.5 rounded ${
              status.includes("Error")
                ? "bg-red-900/50 text-red-300"
                : status.includes("!")
                  ? "bg-green-900/50 text-green-300"
                  : "bg-yellow-900/50 text-yellow-300"
            }`}>
              {status}
            </span>
          )}
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={() => saveToApi(false)}
            className="px-3 py-1.5 text-[13px] text-[#ddd] bg-[#333] hover:bg-[#444] border border-[#555] rounded cursor-pointer transition-colors"
          >
            Save Draft
          </button>
          <button
            onClick={() => saveToApi(true)}
            className="px-3 py-1.5 text-[13px] text-white bg-[#2271b1] hover:bg-[#135e96] border-0 rounded cursor-pointer transition-colors"
          >
            Publish
          </button>
        </div>
      </div>

      {/* GrapeJS editor */}
      <div ref={editorRef} className="flex-1 w-full" />
    </div>
  );
}
