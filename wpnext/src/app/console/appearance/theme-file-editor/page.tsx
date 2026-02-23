import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

const themeFiles = [
  "style.css",
  "functions.php",
  "index.php",
  "header.php",
  "footer.php",
  "sidebar.php",
  "single.php",
  "page.php",
  "archive.php",
  "search.php",
  "404.php",
  "comments.php",
  "screenshot.png",
];

export default function ThemeFileEditorPage() {
  return (
    <div>
      <WPPageHeader title="Edit Themes" />

      <WPNotice variant="warning" dismissible>
        <p>
          <strong>WordPress 6.9.1 is available!</strong>{" "}
          <a href="/console/updates" className="text-[#2271b1] no-underline hover:text-[#135e96]">
            Please update now
          </a>
          .
        </p>
      </WPNotice>

      <WPNotice variant="warning">
        <p>
          <strong>Warning:</strong> Making changes to active theme files is not
          recommended. If something goes wrong, your site may become unusable.
        </p>
      </WPNotice>

      {/* Theme selector */}
      <div className="mt-5 flex items-center justify-end gap-2 mb-4">
        <label className="text-[13px] text-[#1d2327] font-semibold">
          Select theme to edit:
        </label>
        <select className="border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]">
          <option>Twenty Twenty-Five</option>
          <option>Twenty Twenty-Four</option>
          <option>Twenty Twenty-Three</option>
        </select>
        <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
          Select
        </button>
      </div>

      <div className="flex gap-5 flex-wrap">
        {/* Left side: Code editor */}
        <div className="flex-[3] min-w-[400px]">
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <div className="px-3 py-2 border-b border-[#c3c4c7] bg-[#f6f7f7]">
              <span className="text-[13px] text-[#50575e]">
                Selected file: <strong>style.css</strong>
              </span>
            </div>
            <div className="flex">
              {/* Line numbers */}
              <div className="bg-[#f6f7f7] border-r border-[#c3c4c7] px-2 py-3 text-right select-none shrink-0 w-[50px]">
                {Array.from({ length: 20 }, (_, i) => (
                  <div key={i} className="text-[12px] text-[#a7aaad] leading-[1.6] font-mono">
                    {i + 1}
                  </div>
                ))}
              </div>
              {/* Editor area */}
              <textarea
                rows={20}
                className="flex-1 border-0 p-3 text-[12px] font-mono text-[#1d2327] leading-[1.6] resize-vertical outline-none"
                defaultValue={`/*
Theme Name: Twenty Twenty-Five
Theme URI: https://wordpress.org/themes/twentytwentyfive/
Author: the WordPress team
Author URI: https://wordpress.org
Description: Twenty Twenty-Five is designed to be flexible...
Version: 1.0
Requires at least: 6.7
Tested up to: 6.9
Requires PHP: 7.2
License: GNU General Public License v2 or later
License URI: http://www.gnu.org/licenses/gpl-2.0.html
Text Domain: twentytwentyfive
Tags: one-column, custom-colors, custom-menu...
*/`}
              />
            </div>
            <div className="px-3 py-3 border-t border-[#c3c4c7]">
              <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
                Update File
              </button>
            </div>
          </div>
        </div>

        {/* Right side: File tree */}
        <div className="flex-1 min-w-[200px]">
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h3 className="text-[13px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              Theme Files
            </h3>
            <ul className="m-0 p-0 list-none">
              {themeFiles.map((file) => (
                <li key={file} className="border-b border-[#f0f0f1] last:border-b-0">
                  <a
                    href="#"
                    className="block px-3 py-1.5 text-[13px] text-[#2271b1] no-underline hover:bg-[#f6f7f7] hover:text-[#135e96] transition-colors"
                  >
                    {file}
                  </a>
                </li>
              ))}
            </ul>
          </div>
        </div>
      </div>
    </div>
  );
}
