"use client";

import { useState } from "react";

interface HealthIssue {
  title: string;
  badge: "Security" | "Performance";
  description?: string;
}

interface InfoSection {
  title: string;
  fields?: { label: string; value: string }[];
}

interface WPSiteHealthProps {
  criticalIssues?: HealthIssue[];
  recommendedImprovements?: HealthIssue[];
  passedTests?: HealthIssue[];
}

const defaultCriticalIssues: HealthIssue[] = [
  {
    title: "WordPress update available (6.9.1)",
    badge: "Security",
    description:
      "A new version of WordPress is available. Updating to the latest version is important for security and performance. Please update WordPress to keep your site safe.",
  },
  {
    title: "The REST API encountered an error",
    badge: "Performance",
    description:
      "The REST API is one way that WordPress and other applications communicate with the server. One example is the block editor screen, which relies on the REST API to display and save your posts and pages.",
  },
];

const defaultRecommendedImprovements: HealthIssue[] = [
  {
    title: "You should remove inactive plugins",
    badge: "Security",
    description:
      "Inactive plugins are tempting targets for attackers. If you are not going to use a plugin, it is best to remove it entirely.",
  },
  {
    title: "You should remove inactive themes",
    badge: "Security",
    description:
      "Themes add flavour to your WordPress website. However, flavor can become stale. Remove inactive themes to keep your site healthy.",
  },
  {
    title: "A scheduled event has failed",
    badge: "Performance",
    description:
      "A scheduled event is an action that WordPress triggers on a routine basis. A failed event may indicate a problem with your server configuration or a conflict with a plugin.",
  },
];

const defaultPassedTests: HealthIssue[] = [
  {
    title: "Your site is using an active PHP version",
    badge: "Performance",
  },
  {
    title: "Your SQL server is up to date",
    badge: "Performance",
  },
  {
    title: "Your site uses HTTPS",
    badge: "Security",
  },
];

const defaultInfoSections: InfoSection[] = [
  {
    title: "WordPress",
    fields: [
      { label: "Version", value: "6.9.1" },
      { label: "Site Language", value: "en_US" },
      { label: "User Language", value: "en_US" },
      { label: "Timezone", value: "UTC+0" },
      { label: "Home URL", value: "https://example.com" },
      { label: "Site URL", value: "https://example.com" },
      { label: "Permalink Structure", value: "/%postname%/" },
      { label: "Multisite", value: "No" },
    ],
  },
  {
    title: "Directories and Sizes",
    fields: [
      { label: "WordPress directory location", value: "/var/www/html/" },
      { label: "WordPress directory size", value: "68.42 MB" },
      { label: "Uploads directory location", value: "/var/www/html/wp-content/uploads/" },
      { label: "Uploads directory size", value: "4.12 MB" },
      { label: "Themes directory location", value: "/var/www/html/wp-content/themes/" },
      { label: "Themes directory size", value: "22.85 MB" },
      { label: "Plugins directory location", value: "/var/www/html/wp-content/plugins/" },
      { label: "Plugins directory size", value: "15.30 MB" },
      { label: "Database size", value: "5.44 MB" },
      { label: "Total installation size", value: "116.13 MB" },
    ],
  },
  {
    title: "Active Theme",
    fields: [
      { label: "Name", value: "Twenty Twenty-Five" },
      { label: "Version", value: "1.0" },
      { label: "Author", value: "the WordPress team" },
      { label: "Parent theme", value: "None" },
    ],
  },
  {
    title: "Active Plugins",
    fields: [
      { label: "Akismet Anti-spam", value: "Version 5.3 by Automattic" },
      { label: "Hello Dolly", value: "Version 1.7.2 by Matt Mullenweg" },
    ],
  },
  {
    title: "Media Handling",
    fields: [
      { label: "Active editor", value: "WP_Image_Editor_Imagick" },
      { label: "ImageMagick version", value: "1800" },
      { label: "Max file size", value: "128 MB" },
    ],
  },
  {
    title: "Server",
    fields: [
      { label: "Server architecture", value: "Linux 5.15.0 x86_64" },
      { label: "Web server", value: "nginx/1.24.0" },
      { label: "PHP version", value: "8.2.12" },
      { label: "PHP memory limit", value: "256M" },
      { label: "PHP max input variables", value: "1000" },
      { label: "PHP max post size", value: "128M" },
      { label: "cURL version", value: "8.4.0" },
      { label: "SUHOSIN installed", value: "No" },
    ],
  },
  {
    title: "Database",
    fields: [
      { label: "Extension", value: "mysqli" },
      { label: "Server version", value: "8.0.35" },
      { label: "Client version", value: "mysqlnd 8.2.12" },
      { label: "Database charset", value: "utf8mb4" },
      { label: "Database collation", value: "utf8mb4_unicode_520_ci" },
      { label: "Max allowed packet size", value: "67108864" },
    ],
  },
  {
    title: "WordPress Constants",
    fields: [
      { label: "ABSPATH", value: "/var/www/html/" },
      { label: "WP_HOME", value: "Undefined" },
      { label: "WP_SITEURL", value: "Undefined" },
      { label: "WP_CONTENT_DIR", value: "/var/www/html/wp-content" },
      { label: "WP_PLUGIN_DIR", value: "/var/www/html/wp-content/plugins" },
      { label: "WP_DEBUG", value: "Disabled" },
      { label: "WP_DEBUG_LOG", value: "Disabled" },
      { label: "WP_DEBUG_DISPLAY", value: "Enabled" },
      { label: "SCRIPT_DEBUG", value: "Disabled" },
      { label: "WP_CACHE", value: "Disabled" },
    ],
  },
  {
    title: "Filesystem Permissions",
    fields: [
      { label: "WordPress directory", value: "Writable" },
      { label: "wp-content directory", value: "Writable" },
      { label: "Uploads directory", value: "Writable" },
      { label: "Plugins directory", value: "Writable" },
      { label: "Themes directory", value: "Writable" },
    ],
  },
];

/* ---------- Chevron icon ---------- */
function ChevronIcon({ expanded }: { expanded: boolean }) {
  return (
    <svg
      className={`w-5 h-5 text-[#50575e] transition-transform duration-200 ${
        expanded ? "rotate-180" : ""
      }`}
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
      strokeWidth={2}
    >
      <path strokeLinecap="round" strokeLinejoin="round" d="M19 9l-7 7-7-7" />
    </svg>
  );
}

/* ---------- Badge ---------- */
function Badge({ type }: { type: "Security" | "Performance" }) {
  const bg = type === "Security" ? "bg-[#2271b1]" : "bg-[#b32d2e]";
  return (
    <span
      className={`${bg} text-white text-[11px] leading-[1.4] px-2 py-0.5 rounded-sm font-normal whitespace-nowrap`}
    >
      {type}
    </span>
  );
}

/* ---------- Issue row ---------- */
function IssueRow({
  issue,
  defaultExpanded = false,
}: {
  issue: HealthIssue;
  defaultExpanded?: boolean;
}) {
  const [expanded, setExpanded] = useState(defaultExpanded);

  return (
    <div className="bg-white border border-[#c3c4c7] mb-[-1px]">
      <button
        type="button"
        onClick={() => setExpanded(!expanded)}
        className="w-full flex items-center justify-between px-3 py-2.5 text-left cursor-pointer hover:bg-[#f6f7f7] transition-colors"
      >
        <span className="text-[13px] text-[#1d2327] leading-[1.5] mr-3 flex-1">
          {issue.title}
        </span>
        <span className="flex items-center gap-2 shrink-0">
          <Badge type={issue.badge} />
          <ChevronIcon expanded={expanded} />
        </span>
      </button>
      {expanded && issue.description && (
        <div className="px-3 pb-3 pt-0">
          <p className="text-[13px] text-[#50575e] leading-[1.6] m-0">
            {issue.description}
          </p>
        </div>
      )}
    </div>
  );
}

/* ---------- Info section ---------- */
function InfoSectionRow({ section }: { section: InfoSection }) {
  const [expanded, setExpanded] = useState(false);

  return (
    <div className="bg-white border border-[#c3c4c7] mb-[-1px]">
      <button
        type="button"
        onClick={() => setExpanded(!expanded)}
        className="w-full flex items-center justify-between px-3 py-2.5 text-left cursor-pointer hover:bg-[#f6f7f7] transition-colors"
      >
        <span className="text-[14px] font-semibold text-[#1d2327] leading-[1.5]">
          {section.title}
        </span>
        <ChevronIcon expanded={expanded} />
      </button>
      {expanded && section.fields && (
        <div className="border-t border-[#c3c4c7]">
          <table className="w-full text-[13px]">
            <tbody>
              {section.fields.map((field, idx) => (
                <tr
                  key={idx}
                  className={idx % 2 === 0 ? "bg-[#f6f7f7]" : "bg-white"}
                >
                  <td className="px-3 py-2 text-[#1d2327] font-medium w-[200px] align-top">
                    {field.label}
                  </td>
                  <td className="px-3 py-2 text-[#50575e] align-top">
                    {field.value}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}

/* ---------- Progress circle ---------- */
function ProgressCircle({ criticalCount }: { criticalCount: number }) {
  const color =
    criticalCount > 0 ? "#b32d2e" : "#00a32a";
  const label =
    criticalCount > 0 ? "Should be improved" : "Good";
  const percentage = criticalCount > 0 ? 54 : 100;
  const circumference = 2 * Math.PI * 54;
  const offset = circumference - (percentage / 100) * circumference;

  return (
    <div className="flex flex-col items-center mt-4 mb-6">
      <div className="relative w-[148px] h-[148px]">
        {/* Background ring */}
        <svg
          className="w-full h-full -rotate-90"
          viewBox="0 0 120 120"
        >
          <circle
            cx="60"
            cy="60"
            r="54"
            fill="none"
            stroke="#dcdcde"
            strokeWidth="8"
          />
          <circle
            cx="60"
            cy="60"
            r="54"
            fill="none"
            stroke={color}
            strokeWidth="8"
            strokeDasharray={circumference}
            strokeDashoffset={offset}
            strokeLinecap="round"
            className="transition-all duration-700 ease-out"
          />
        </svg>
        {/* Center text */}
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <span
            className="text-[32px] font-semibold leading-none"
            style={{ color }}
          >
            {percentage}%
          </span>
        </div>
      </div>
      <span className="text-[14px] text-[#50575e] mt-2">{label}</span>
    </div>
  );
}

/* ========== Main component ========== */
export default function WPSiteHealth({
  criticalIssues = defaultCriticalIssues,
  recommendedImprovements = defaultRecommendedImprovements,
  passedTests = defaultPassedTests,
}: WPSiteHealthProps) {
  const [activeTab, setActiveTab] = useState<"status" | "info">("status");
  const [showPassed, setShowPassed] = useState(false);

  return (
    <div className="max-w-[800px] mx-auto py-6 px-4">
      {/* ---------- Title ---------- */}
      <h1 className="text-[23px] font-normal text-[#1d2327] text-center m-0 leading-[1.3]">
        Site Health
      </h1>

      {/* ---------- Progress circle ---------- */}
      <ProgressCircle criticalCount={criticalIssues.length} />

      {/* ---------- Tab bar ---------- */}
      <div className="flex justify-center gap-6 border-b border-[#c3c4c7]">
        <button
          type="button"
          onClick={() => setActiveTab("status")}
          className={`text-[14px] pb-2 cursor-pointer bg-transparent border-0 transition-colors ${
            activeTab === "status"
              ? "border-b-2 border-[#2271b1] text-[#1d2327] font-semibold"
              : "text-[#50575e] hover:text-[#2271b1]"
          }`}
        >
          Status
        </button>
        <button
          type="button"
          onClick={() => setActiveTab("info")}
          className={`text-[14px] pb-2 cursor-pointer bg-transparent border-0 transition-colors ${
            activeTab === "info"
              ? "border-b-2 border-[#2271b1] text-[#1d2327] font-semibold"
              : "text-[#50575e] hover:text-[#2271b1]"
          }`}
        >
          Info
        </button>
      </div>

      {/* ==================== Status tab ==================== */}
      {activeTab === "status" && (
        <div>
          {/* Site Health Status heading */}
          <h2 className="text-[16px] font-semibold text-[#1d2327] mt-6 mb-1">
            Site Health Status
          </h2>
          <p className="text-[13px] text-[#50575e] leading-[1.6] mt-0 mb-6">
            The site health check shows information about your WordPress
            configuration and items that may need your attention.
          </p>

          {/* ---------- Critical issues ---------- */}
          {criticalIssues.length > 0 && (
            <div className="mb-6">
              <h3 className="text-[16px] font-semibold text-[#1d2327] mt-6 mb-1">
                {criticalIssues.length} critical issue
                {criticalIssues.length !== 1 && "s"}
              </h3>
              <p className="text-[13px] text-[#50575e] leading-[1.6] mt-0 mb-3">
                Critical issues that should be addressed as soon as possible to
                improve your site&apos;s security and performance.
              </p>
              <div>
                {criticalIssues.map((issue, idx) => (
                  <IssueRow
                    key={idx}
                    issue={issue}
                    defaultExpanded={idx === 0}
                  />
                ))}
              </div>
            </div>
          )}

          {/* ---------- Recommended improvements ---------- */}
          {recommendedImprovements.length > 0 && (
            <div className="mb-6">
              <h3 className="text-[16px] font-semibold text-[#1d2327] mt-6 mb-1">
                {recommendedImprovements.length} recommended improvement
                {recommendedImprovements.length !== 1 && "s"}
              </h3>
              <p className="text-[13px] text-[#50575e] leading-[1.6] mt-0 mb-3">
                These items are not as critical but should still be addressed to
                improve your site&apos;s health.
              </p>
              <div>
                {recommendedImprovements.map((issue, idx) => (
                  <IssueRow key={idx} issue={issue} />
                ))}
              </div>
            </div>
          )}

          {/* ---------- Passed tests ---------- */}
          {passedTests.length > 0 && (
            <div className="flex flex-col items-center mt-8">
              <button
                type="button"
                onClick={() => setShowPassed(!showPassed)}
                className="inline-flex items-center gap-2 bg-transparent border border-[#2271b1] text-[#2271b1] text-[13px] px-3 py-1 rounded-sm cursor-pointer hover:bg-[#f0f6fc] transition-colors"
              >
                <svg
                  className="w-4 h-4 text-[#00a32a]"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                  strokeWidth={2.5}
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    d="M5 13l4 4L19 7"
                  />
                </svg>
                Passed tests ({passedTests.length})
                <ChevronIcon expanded={showPassed} />
              </button>

              {showPassed && (
                <div className="w-full mt-4">
                  {passedTests.map((issue, idx) => (
                    <IssueRow key={idx} issue={issue} />
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* ==================== Info tab ==================== */}
      {activeTab === "info" && (
        <div className="mt-6">
          <p className="text-[13px] text-[#50575e] leading-[1.6] mt-0 mb-4">
            This page can show you every detail about the configuration of your
            WordPress website. For any improvements that could be made, the Site
            Health Status tab will inform you.
          </p>
          <div>
            {defaultInfoSections.map((section, idx) => (
              <InfoSectionRow key={idx} section={section} />
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
