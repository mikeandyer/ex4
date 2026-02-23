"use client";

import { useState } from "react";
import Link from "next/link";

interface WPBlockEditorProps {
  postType: "post" | "page";
  title?: string;
  documentSettings?: { label: string; value: string }[];
  backHref: string;
}

const defaultPostSettings: { label: string; value: string }[] = [
  { label: "Status", value: "Draft" },
  { label: "Publish", value: "Immediately" },
  { label: "Slug", value: "" },
  { label: "Author", value: "admin" },
  { label: "Template", value: "Single Posts" },
  { label: "Discussion", value: "Open" },
  { label: "Format", value: "Standard" },
];

const defaultPageSettings: { label: string; value: string }[] = [
  { label: "Status", value: "Draft" },
  { label: "Publish", value: "Immediately" },
  { label: "Slug", value: "" },
  { label: "Author", value: "admin" },
  { label: "Template", value: "Default template" },
  { label: "Discussion", value: "Open" },
];

export default function WPBlockEditor({
  postType,
  title,
  documentSettings,
  backHref,
}: WPBlockEditorProps) {
  const [activeTab, setActiveTab] = useState<"post" | "block">("post");
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [categoriesOpen, setCategoriesOpen] = useState(false);
  const [tagsOpen, setTagsOpen] = useState(false);

  const typeLabel = postType === "post" ? "Post" : "Page";
  const settings =
    documentSettings ??
    (postType === "post" ? defaultPostSettings : defaultPageSettings);

  return (
    <div className="flex flex-col h-screen w-screen overflow-hidden bg-white">
      {/* ===== Top Bar ===== */}
      <header className="h-[56px] min-h-[56px] bg-white border-b border-[#e0e0e0] flex items-center justify-between px-4 z-50">
        {/* Left section */}
        <div className="flex items-center gap-1.5">
          {/* WordPress logo — back link */}
          <Link
            href={backHref}
            className="flex items-center justify-center w-8 h-8 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
            aria-label={`Back to ${typeLabel}s`}
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-6 h-6 fill-current"
            >
              <path d="M12 2C6.477 2 2 6.477 2 12s4.477 10 10 10 10-4.477 10-10S17.523 2 12 2zm0 1c4.971 0 9 4.029 9 9s-4.029 9-9 9-9-4.029-9-9 4.029-9 9-9zm-1.537 2.879L6.2 16.268A7.926 7.926 0 014.1 12c0-1.63.49-3.146 1.332-4.41l3.464 8.386L10.463 5.88zm1.537.148c1.455 0 2.77.525 3.808 1.384l-.152.004c-.73 0-1.248.568-1.248 1.175 0 .546.316 1.008.652 1.555.253.436.547 1.003.547 1.816 0 .563-.217 1.218-.502 2.13l-.658 2.197-2.383-7.094a13.986 13.986 0 01-.574-.024c-.27-.022-.302-.38-.032-.402 0 0 .82-.072 1.558-.072.734 0 1.49.072 1.49.072.271.02.239.406-.032.402l-.526.024 2.04 6.06.842-2.592c.488-1.162.71-2.098.71-2.87 0-.773-.278-1.308-.517-1.724-.318-.517-.616-1.008-.616-1.555 0-.608.46-1.175 1.113-1.175h.083A7.898 7.898 0 0019.9 12c0 1.882-.656 3.61-1.75 4.969l-3.14-8.593c.006-.012.006-.024.006-.024l-1.066 3.183-1.989-5.536zm3.815 10.498L12.65 20.67a7.93 7.93 0 01-2.622-.095l2.168-6.3 2.219 6.25z" />
            </svg>
          </Link>

          {/* Divider */}
          <div className="w-px h-6 bg-[#e0e0e0] mx-1" />

          {/* Block inserter "+" button */}
          <button
            className="flex items-center justify-center w-8 h-8 bg-[#2271b1] text-white rounded hover:bg-[#135e96] transition-colors"
            aria-label="Toggle block inserter"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M11 12.5V17.5H12.5V12.5H17.5V11H12.5V6H11V11H6V12.5H11Z" />
            </svg>
          </button>

          {/* Undo */}
          <button
            className="flex items-center justify-center w-8 h-8 text-[#a7aaad] cursor-not-allowed"
            disabled
            aria-label="Undo"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M18.3 11.7c-.6-4.2-4.3-7.3-8.7-6.8-2.9.4-5.3 2.4-6.2 5.1L2 10.3V6h1v2.8c1-2.5 3.2-4.5 6-5.1 5-1 9.8 2.3 10.6 7L18.3 11.7zM7 12.5H3v4h1v-2.8c1 2.5 3.2 4.5 6 5.1 4.3.8 8.5-1.7 9.7-5.8l-1.3-.4c-1 3.4-4.4 5.4-7.9 4.8-2.3-.4-4.2-2-5.2-4.1V16H4v-3.5z" />
            </svg>
          </button>

          {/* Redo */}
          <button
            className="flex items-center justify-center w-8 h-8 text-[#a7aaad] cursor-not-allowed"
            disabled
            aria-label="Redo"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M5.7 11.7c.6-4.2 4.3-7.3 8.7-6.8 2.9.4 5.3 2.4 6.2 5.1L22 10.3V6h-1v2.8c-1-2.5-3.2-4.5-6-5.1-5-1-9.8 2.3-10.6 7L5.7 11.7zM17 12.5h4v4h-1v-2.8c-1 2.5-3.2 4.5-6 5.1-4.3.8-8.5-1.7-9.7-5.8l1.3-.4c1 3.4 4.4 5.4 7.9 4.8 2.3-.4 4.2-2 5.2-4.1V16h1v-3.5z" />
            </svg>
          </button>

          {/* List view */}
          <button
            className="flex items-center justify-center w-8 h-8 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
            aria-label="List view"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M4 7h16v1.5H4V7zm0 4.5h16V13H4v-1.5zm0 4.5h16v1.5H4V16z" />
            </svg>
          </button>
        </div>

        {/* Center — document title / search */}
        <div className="flex-1 flex justify-center px-4">
          <div className="border border-[#e0e0e0] rounded px-3 py-1 text-[13px] text-[#1e1e1e] min-w-[220px] max-w-[360px] w-full text-center truncate bg-white hover:border-[#2271b1] transition-colors cursor-pointer">
            {title ? title : "No title"} &middot; {typeLabel}
          </div>
        </div>

        {/* Right section */}
        <div className="flex items-center gap-2">
          {/* Save draft */}
          <button className="text-[#2271b1] text-[13px] hover:text-[#135e96] transition-colors whitespace-nowrap">
            Save draft
          </button>

          {/* Preview icons: desktop / tablet / mobile */}
          <div className="flex items-center border-l border-[#e0e0e0] pl-2 ml-1 gap-0.5">
            {/* Desktop */}
            <button
              className="flex items-center justify-center w-7 h-7 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
              aria-label="Desktop preview"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                viewBox="0 0 24 24"
                className="w-[18px] h-[18px] fill-current"
              >
                <path d="M20.5 16h-17V7c0-.3.2-.5.5-.5h16c.3 0 .5.2.5.5v9zM4 17.5h16c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2H4c-1.1 0-2 .9-2 2v8.5c0 1.1.9 2 2 2zm-2 1h20v1.5H2V18.5z" />
              </svg>
            </button>
            {/* Tablet */}
            <button
              className="flex items-center justify-center w-7 h-7 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
              aria-label="Tablet preview"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                viewBox="0 0 24 24"
                className="w-[18px] h-[18px] fill-current"
              >
                <path d="M17 4H7c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h10c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm.5 14c0 .3-.2.5-.5.5H7c-.3 0-.5-.2-.5-.5V6c0-.3.2-.5.5-.5h10c.3 0 .5.2.5.5v12zm-4-1h-3v1.5h3V17z" />
              </svg>
            </button>
            {/* Mobile */}
            <button
              className="flex items-center justify-center w-7 h-7 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
              aria-label="Mobile preview"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                viewBox="0 0 24 24"
                className="w-[18px] h-[18px] fill-current"
              >
                <path d="M15 4H9c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h6c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm.5 14c0 .3-.2.5-.5.5H9c-.3 0-.5-.2-.5-.5V6c0-.3.2-.5.5-.5h6c.3 0 .5.2.5.5v12zm-2-1h-3v1.5h3V17z" />
              </svg>
            </button>
          </div>

          {/* Publish button */}
          <button className="bg-[#2271b1] text-white text-[13px] px-4 py-1.5 rounded hover:bg-[#135e96] transition-colors whitespace-nowrap">
            Publish
          </button>

          {/* Settings toggle (gear icon) */}
          <button
            onClick={() => setSidebarOpen(!sidebarOpen)}
            className={`flex items-center justify-center w-8 h-8 transition-colors ${
              sidebarOpen
                ? "text-[#2271b1]"
                : "text-[#1e1e1e] hover:text-[#2271b1]"
            }`}
            aria-label="Toggle settings"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M12 4c-4.4 0-8 3.6-8 8s3.6 8 8 8 8-3.6 8-8-3.6-8-8-8zm0 14.5c-3.6 0-6.5-2.9-6.5-6.5S8.4 5.5 12 5.5s6.5 2.9 6.5 6.5-2.9 6.5-6.5 6.5zm0-9c-1.4 0-2.5 1.1-2.5 2.5s1.1 2.5 2.5 2.5 2.5-1.1 2.5-2.5-1.1-2.5-2.5-2.5zm0 3.5c-.6 0-1-.4-1-1s.4-1 1-1 1 .4 1 1-.4 1-1 1z" />
            </svg>
          </button>

          {/* Three-dot (more options) menu */}
          <button
            className="flex items-center justify-center w-8 h-8 text-[#1e1e1e] hover:text-[#2271b1] transition-colors"
            aria-label="Options"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              className="w-5 h-5 fill-current"
            >
              <path d="M13 19h-2v-2h2v2zm0-6h-2v-2h2v2zm0-6h-2V5h2v2z" />
            </svg>
          </button>
        </div>
      </header>

      {/* ===== Main Content Area ===== */}
      <div className="flex flex-1 overflow-hidden">
        {/* Editor canvas */}
        <main className="flex-1 overflow-y-auto bg-white">
          <div className="max-w-[840px] mx-auto pt-12 px-12 pb-24">
            {/* Title field */}
            <input
              type="text"
              defaultValue={title ?? ""}
              placeholder="Add title"
              className="text-[2.5rem] font-bold text-[#1e1e1e] border-0 outline-none w-full placeholder:text-[#8c8f94] bg-transparent leading-tight"
              readOnly
            />

            {/* Content placeholder */}
            <p className="text-[16px] text-[#8c8f94] mt-6 leading-relaxed">
              Type / to choose a block
            </p>
          </div>
        </main>

        {/* Right sidebar */}
        {sidebarOpen && (
          <aside className="w-[280px] min-w-[280px] border-l border-[#e0e0e0] bg-white flex flex-col overflow-hidden">
            {/* Sidebar header with tabs and close button */}
            <div className="flex items-center border-b border-[#e0e0e0]">
              <div className="flex flex-1">
                <button
                  onClick={() => setActiveTab("post")}
                  className={`flex-1 text-[13px] font-semibold py-3 text-center transition-colors relative ${
                    activeTab === "post"
                      ? "text-[#1e1e1e]"
                      : "text-[#757575] hover:text-[#1e1e1e]"
                  }`}
                >
                  {typeLabel}
                  {activeTab === "post" && (
                    <span className="absolute bottom-0 left-0 right-0 h-[2px] bg-[#2271b1]" />
                  )}
                </button>
                <button
                  onClick={() => setActiveTab("block")}
                  className={`flex-1 text-[13px] font-semibold py-3 text-center transition-colors relative ${
                    activeTab === "block"
                      ? "text-[#1e1e1e]"
                      : "text-[#757575] hover:text-[#1e1e1e]"
                  }`}
                >
                  Block
                  {activeTab === "block" && (
                    <span className="absolute bottom-0 left-0 right-0 h-[2px] bg-[#2271b1]" />
                  )}
                </button>
              </div>
              {/* Close sidebar button */}
              <button
                onClick={() => setSidebarOpen(false)}
                className="flex items-center justify-center w-8 h-8 text-[#757575] hover:text-[#1e1e1e] transition-colors mr-1"
                aria-label="Close settings"
              >
                <svg
                  xmlns="http://www.w3.org/2000/svg"
                  viewBox="0 0 24 24"
                  className="w-5 h-5 fill-current"
                >
                  <path d="M13 11.8l6.1-6.3-1-1-6.1 6.2-6.1-6.2-1 1 6.1 6.3-6.5 6.7 1 1 6.5-6.6 6.5 6.6 1-1z" />
                </svg>
              </button>
            </div>

            {/* Sidebar body */}
            <div className="flex-1 overflow-y-auto">
              {activeTab === "post" ? (
                <div className="py-2">
                  {/* Document settings rows */}
                  {settings.map((setting, idx) => (
                    <div
                      key={idx}
                      className="flex justify-between items-center py-2 px-4 text-[13px]"
                    >
                      <span className="text-[#1e1e1e]">{setting.label}</span>
                      <button className="text-[#2271b1] hover:text-[#135e96] transition-colors">
                        {setting.value || "(no slug)"}
                      </button>
                    </div>
                  ))}

                  {/* Divider */}
                  <div className="border-t border-[#e0e0e0] my-2" />

                  {/* Featured image */}
                  <div className="mx-4 my-3">
                    <h3 className="text-[13px] font-semibold text-[#1e1e1e] mb-2">
                      Featured image
                    </h3>
                    <button className="w-full border border-dashed border-[#c3c4c7] rounded py-4 text-center text-[13px] text-[#2271b1] hover:border-[#2271b1] transition-colors">
                      Set featured image
                    </button>
                  </div>

                  {/* Divider */}
                  <div className="border-t border-[#e0e0e0] my-2" />

                  {/* Excerpt */}
                  <div className="px-4 my-3">
                    <h3 className="text-[13px] font-semibold text-[#1e1e1e] mb-2">
                      Excerpt
                    </h3>
                    <button className="text-[#2271b1] text-[13px] hover:text-[#135e96] transition-colors">
                      Add an excerpt&hellip;
                    </button>
                  </div>

                  {/* Divider */}
                  <div className="border-t border-[#e0e0e0] my-2" />

                  {/* Categories (post only) */}
                  {postType === "post" && (
                    <>
                      <button
                        onClick={() => setCategoriesOpen(!categoriesOpen)}
                        className="flex items-center justify-between w-full px-4 py-2.5 text-[13px] font-semibold text-[#1e1e1e] hover:bg-[#f6f7f7] transition-colors"
                      >
                        <span>Categories</span>
                        <svg
                          xmlns="http://www.w3.org/2000/svg"
                          viewBox="0 0 24 24"
                          className={`w-5 h-5 fill-current text-[#757575] transition-transform ${
                            categoriesOpen ? "rotate-180" : ""
                          }`}
                        >
                          <path d="M17.5 11.6L12 16l-5.5-4.4.9-1.2L12 14l4.5-3.6 1 1.2z" />
                        </svg>
                      </button>
                      {categoriesOpen && (
                        <div className="px-4 pb-3">
                          <label className="flex items-center gap-2 text-[13px] text-[#1e1e1e] py-1">
                            <input
                              type="checkbox"
                              defaultChecked
                              className="accent-[#2271b1]"
                              readOnly
                            />
                            Uncategorized
                          </label>
                          <button className="text-[#2271b1] text-[13px] hover:text-[#135e96] transition-colors mt-2">
                            Add New Category
                          </button>
                        </div>
                      )}

                      <div className="border-t border-[#e0e0e0]" />

                      {/* Tags */}
                      <button
                        onClick={() => setTagsOpen(!tagsOpen)}
                        className="flex items-center justify-between w-full px-4 py-2.5 text-[13px] font-semibold text-[#1e1e1e] hover:bg-[#f6f7f7] transition-colors"
                      >
                        <span>Tags</span>
                        <svg
                          xmlns="http://www.w3.org/2000/svg"
                          viewBox="0 0 24 24"
                          className={`w-5 h-5 fill-current text-[#757575] transition-transform ${
                            tagsOpen ? "rotate-180" : ""
                          }`}
                        >
                          <path d="M17.5 11.6L12 16l-5.5-4.4.9-1.2L12 14l4.5-3.6 1 1.2z" />
                        </svg>
                      </button>
                      {tagsOpen && (
                        <div className="px-4 pb-3">
                          <div className="flex gap-2">
                            <input
                              type="text"
                              placeholder="Add New Tag"
                              className="flex-1 border border-[#e0e0e0] rounded px-2 py-1 text-[13px] outline-none focus:border-[#2271b1] transition-colors"
                              readOnly
                            />
                            <button className="text-[#2271b1] text-[13px] hover:text-[#135e96] transition-colors whitespace-nowrap">
                              Add
                            </button>
                          </div>
                          <p className="text-[12px] text-[#757575] mt-1.5">
                            Separate with commas or the Enter key.
                          </p>
                        </div>
                      )}
                    </>
                  )}
                </div>
              ) : (
                /* Block tab — empty state */
                <div className="flex flex-col items-center justify-center py-12 px-4 text-center">
                  <svg
                    xmlns="http://www.w3.org/2000/svg"
                    viewBox="0 0 24 24"
                    className="w-12 h-12 fill-current text-[#c3c4c7] mb-3"
                  >
                    <path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm.5 16c0 .3-.2.5-.5.5H5c-.3 0-.5-.2-.5-.5V5c0-.3.2-.5.5-.5h14c.3 0 .5.2.5.5v14z" />
                  </svg>
                  <p className="text-[13px] text-[#757575]">
                    No block selected.
                  </p>
                </div>
              )}
            </div>
          </aside>
        )}
      </div>

      {/* ===== Bottom Bar ===== */}
      <footer className="h-[28px] min-h-[28px] bg-white border-t border-[#e0e0e0] flex items-center px-4">
        <span className="text-[13px] text-[#1e1e1e]">{typeLabel}</span>
      </footer>
    </div>
  );
}
