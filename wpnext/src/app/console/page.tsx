export default function DashboardPage() {
  return (
    <div>
      {/* Page title */}
      <h1 className="text-[23px] font-normal text-[#1d2327] leading-[1.3] py-2.5 m-0">
        Dashboard
      </h1>

      {/* Welcome panel */}
      <div className="bg-white border border-[#c3c4c7] shadow-sm mb-5">
        <div className="p-6">
          <h2 className="text-[21px] font-normal text-[#1d2327] m-0 mb-3">
            Welcome to WordPress!
          </h2>
          <p className="text-[13px] text-[#50575e] mb-4">
            We&apos;ve assembled some links to get you started:
          </p>

          <div className="flex flex-wrap gap-6">
            {/* Get Started column */}
            <div className="flex-1 min-w-[200px]">
              <h3 className="text-[14px] font-semibold text-[#1d2327] mb-2">
                Get Started
              </h3>
              <a
                href="/console/appearance"
                className="inline-block bg-[#2271b1] text-white text-[13px] px-2.5 py-1 rounded-sm no-underline hover:bg-[#135e96] transition-colors mb-3"
              >
                Customize Your Site
              </a>
              <p className="text-[13px] text-[#50575e]">
                or,{" "}
                <a href="/console/appearance/themes" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                  change your theme completely
                </a>
              </p>
            </div>

            {/* Next Steps column */}
            <div className="flex-1 min-w-[200px]">
              <h3 className="text-[14px] font-semibold text-[#1d2327] mb-2">
                Next Steps
              </h3>
              <ul className="m-0 p-0 list-none text-[13px] space-y-1.5">
                <li>
                  <a href="/console/posts/new" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    Write your first blog post
                  </a>
                </li>
                <li>
                  <a href="/console/pages/new" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    Add an About page
                  </a>
                </li>
                <li>
                  <a href="/" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    View your site
                  </a>
                </li>
              </ul>
            </div>

            {/* More Actions column */}
            <div className="flex-1 min-w-[200px]">
              <h3 className="text-[14px] font-semibold text-[#1d2327] mb-2">
                More Actions
              </h3>
              <ul className="m-0 p-0 list-none text-[13px] space-y-1.5">
                <li>
                  <a href="/console/users" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    Manage users
                  </a>
                </li>
                <li>
                  <a href="/console/tools/site-health" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    Site Health
                  </a>
                </li>
              </ul>
            </div>
          </div>
        </div>
      </div>

      {/* Dashboard widgets grid */}
      <div className="flex flex-wrap gap-5">
        {/* Left column */}
        <div className="flex-1 min-w-[300px] space-y-5">
          {/* At a Glance */}
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h2 className="text-[14px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              At a Glance
            </h2>
            <div className="p-3">
              <ul className="m-0 p-0 list-none text-[13px] space-y-1">
                <li className="flex items-center gap-2">
                  <span className="text-[#50575e]">1 Post</span>
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-[#50575e]">1 Page</span>
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-[#50575e]">1 Comment</span>
                </li>
              </ul>
              <p className="text-[13px] text-[#50575e] mt-3">
                WordPress 6.7 running Twenty Twenty-Five theme.
              </p>
            </div>
          </div>

          {/* Activity */}
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h2 className="text-[14px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              Activity
            </h2>
            <div className="p-3">
              <h3 className="text-[13px] font-semibold text-[#1d2327] mb-2">
                Recently Published
              </h3>
              <ul className="m-0 p-0 list-none text-[13px] space-y-1">
                <li className="text-[#50575e]">
                  <span className="text-[#a7aaad] mr-2">Feb 22nd</span>
                  <a href="#" className="text-[#2271b1] no-underline hover:text-[#135e96]">
                    Hello world!
                  </a>
                </li>
              </ul>
            </div>
          </div>
        </div>

        {/* Right column */}
        <div className="flex-1 min-w-[300px] space-y-5">
          {/* Quick Draft */}
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h2 className="text-[14px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              Quick Draft
            </h2>
            <div className="p-3">
              <div className="space-y-3">
                <div>
                  <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                    Title
                  </label>
                  <input
                    type="text"
                    placeholder="What's on your mind?"
                    className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
                  />
                </div>
                <div>
                  <label className="block text-[13px] font-semibold text-[#1d2327] mb-1">
                    Content
                  </label>
                  <textarea
                    rows={3}
                    className="w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none resize-vertical"
                  />
                </div>
                <button className="bg-[#2271b1] text-white text-[13px] px-2.5 py-1 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors">
                  Save Draft
                </button>
              </div>
            </div>
          </div>

          {/* WordPress Events and News */}
          <div className="bg-white border border-[#c3c4c7] shadow-sm">
            <h2 className="text-[14px] font-semibold text-[#1d2327] px-3 py-2 m-0 border-b border-[#c3c4c7]">
              WordPress Events and News
            </h2>
            <div className="p-3 text-[13px] text-[#50575e]">
              <p>Loading events near you...</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
