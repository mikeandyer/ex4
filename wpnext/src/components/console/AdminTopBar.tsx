"use client";

import Link from "next/link";

export default function AdminTopBar() {
  return (
    <div
      id="wpadminbar"
      className="fixed top-0 left-0 right-0 h-8 bg-[#1d2327] text-[#c3c4c7] text-[13px] z-[99999] flex items-center justify-between min-w-0"
    >
      {/* Left section */}
      <div className="flex items-center h-full">
        {/* WordPress logo */}
        <Link
          href="/console"
          className="flex items-center justify-center w-8 h-8 hover:bg-[#32373c] text-[#a0a5aa] hover:text-[#00b9eb] transition-colors"
          aria-label="About WordPress"
        >
          <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
            <path d="M20 10c0-5.51-4.49-10-10-10C4.48 0 0 4.49 0 10c0 5.52 4.48 10 10 10 5.51 0 10-4.48 10-10zM7.78 15.37L4.37 6.22c.55-.02 1.17-.08 1.17-.08.5-.06.44-.86-.06-.83 0 0-1.45.11-2.37.11-.18 0-.37 0-.58-.01C4.12 2.69 6.87 1.11 10 1.11c2.33 0 4.45.87 6.05 2.34-.68-.11-1.65.39-1.65 1.58 0 .74.45 1.36.9 2.1.35.61.55 1.36.55 2.46 0 1.49-1.4 5-1.4 5l-3.03-8.37c.54-.02.82-.17.82-.17.5-.05.44-.74-.06-.72 0 0-1.44.12-2.38.12-.87 0-2.33-.12-2.33-.12-.5-.02-.56.7-.06.72 0 0 .52.12 1.02.14l1.53 4.2-2.18 6.58zm4.41.18L15.9 7.01c.52-1.3.67-2.4.67-3.35 0-.34-.02-.67-.07-.96C17.65 4.24 18.89 6.97 18.89 10c0 2.58-1.03 4.94-2.7 6.65zM6.1 18.09C3.12 16.65 1.11 13.53 1.11 10c0-1.3.23-2.48.72-3.59L6.1 18.09zM10 18.89c-1.32 0-2.63-.32-3.78-.88l2.1-6.08 2.15 5.87c.02.04.04.07.06.1-.82.3-1.67.44-2.53.44v.55z" />
          </svg>
        </Link>

        {/* Site name */}
        <Link
          href="/"
          className="flex items-center h-full px-2.5 hover:bg-[#32373c] hover:text-[#00b9eb] transition-colors"
        >
          <span className="max-w-[160px] truncate">My WordPress Site</span>
        </Link>

        {/* Updates */}
        <Link
          href="/console/update-core"
          className="flex items-center h-full px-2 hover:bg-[#32373c] hover:text-[#00b9eb] transition-colors"
          title="0 updates available"
        >
          <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
            <path d="M10 1c-5 0-9 4-9 9s4 9 9 9 9-4 9-9-4-9-9-9zm0 16c-3.86 0-7-3.14-7-7s3.14-7 7-7 7 3.14 7 7-3.14 7-7 7zm1-11H9v3H6v2h3v3h2v-3h3V9h-3V6z" />
          </svg>
        </Link>

        {/* Comments */}
        <Link
          href="/console/edit-comments"
          className="flex items-center h-full px-2 hover:bg-[#32373c] hover:text-[#00b9eb] transition-colors"
          title="0 comments awaiting moderation"
        >
          <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
            <path d="M10 2c4.42 0 8 3.58 8 8s-3.58 8-8 8c-1.46 0-2.83-.39-4.01-1.07l-4.01.59.85-3.31C2.31 13.14 2 12.1 2 11c0-4.42 3.58-9 8-9zm0-2C4.48 0 0 4.48 0 10c0 1.47.3 2.89.86 4.17l-.83 3.24a1 1 0 001.21 1.21l3.24-.83c1.28.56 2.69.86 4.17.86 5.52 0 10.35-4.48 10.35-10S15.52 0 10 0z" />
          </svg>
        </Link>

        {/* + New */}
        <div className="relative group h-full">
          <button className="flex items-center h-full px-2.5 hover:bg-[#32373c] hover:text-[#00b9eb] transition-colors gap-1">
            <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
              <path d="M10 1c-5 0-9 4-9 9s4 9 9 9 9-4 9-9-4-9-9-9zm0 16c-3.86 0-7-3.14-7-7s3.14-7 7-7 7 3.14 7 7-3.14 7-7 7zm1-11H9v3H6v2h3v3h2v-3h3V9h-3V6z" />
            </svg>
            <span>New</span>
          </button>
          <div className="hidden group-hover:block absolute top-full left-0 bg-[#2c3338] min-w-[160px] shadow-lg">
            <Link href="/console/posts/new" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              Post
            </Link>
            <Link href="/console/media/new" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              Media
            </Link>
            <Link href="/console/pages/new" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              Page
            </Link>
            <Link href="/console/users/new" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              User
            </Link>
          </div>
        </div>
      </div>

      {/* Right section */}
      <div className="flex items-center h-full">
        <div className="relative group h-full">
          <button className="flex items-center h-full px-2.5 hover:bg-[#32373c] hover:text-[#00b9eb] transition-colors gap-2">
            <span>Howdy, <span className="text-white">Admin</span></span>
            <div className="w-4 h-4 rounded-full bg-[#50575e] overflow-hidden">
              <svg className="w-4 h-4 fill-[#a0a5aa]" viewBox="0 0 20 20">
                <path d="M10 10c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z" />
              </svg>
            </div>
          </button>
          <div className="hidden group-hover:block absolute top-full right-0 bg-[#2c3338] min-w-[160px] shadow-lg">
            <Link href="/console/profile" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              Edit Profile
            </Link>
            <Link href="/console/logout" className="block px-4 py-1.5 hover:bg-[#2271b1] hover:text-white transition-colors">
              Log Out
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
}
