import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

const pluginFiles = [
  "hello.php",
  "akismet/akismet.php",
  "akismet/class.akismet.php",
  "akismet/class.akismet-admin.php",
  "akismet/class.akismet-cli.php",
  "akismet/class.akismet-rest-api.php",
  "akismet/class.akismet-widget.php",
  "akismet/views/config.php",
  "akismet/views/notice.php",
];

export default function PluginFileEditorPage() {
  return (
    <div>
      <WPPageHeader title="Edit Plugins" />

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
          <strong>Warning:</strong> Making changes to active plugin files is not
          recommended. If something goes wrong, the plugin may be deactivated.
        </p>
      </WPNotice>

      {/* Plugin selector */}
      <div className="mt-5 flex items-center justify-end gap-2 mb-4">
        <label className="text-[13px] text-[#1d2327] font-semibold">
          Select plugin to edit:
        </label>
        <select className="border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]">
          <option>Akismet Anti-spam: Spam Protection</option>
          <option>Hello Dolly</option>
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
                Selected file: <strong>hello.php</strong>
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
                defaultValue={`<?php
/**
 * @package Hello_Dolly
 * @version 1.7.2
 */
/*
Plugin Name: Hello Dolly
Plugin URI: http://wordpress.org/plugins/hello-dolly/
Description: This is not just a plugin...
Author: Matt Mullenweg
Version: 1.7.2
Author URI: http://ma.tt/
*/

function hello_dolly_get_lyric() {
    /** These are the lyrics to Hello Dolly */
    $lyrics = "Hello, Dolly
Well, hello, Dolly...";
}`}
              />
            </div>
            <div className="px-3 py-3 border-t border-[#c3c4c7]">
              <button className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
                Update File
              </button>
            </div>
          </div>
        </div>

        {/* Right side: File list */}
        <div className="flex-1 min-w-[200px]">
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h3 className="text-[13px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              Plugin Files
            </h3>
            <ul className="m-0 p-0 list-none">
              {pluginFiles.map((file) => (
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
