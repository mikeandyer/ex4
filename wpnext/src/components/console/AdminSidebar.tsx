"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";

interface SubMenuItem {
  label: string;
  href: string;
}

interface MenuItem {
  label: string;
  icon: React.ReactNode;
  href: string;
  submenu?: SubMenuItem[];
}

interface SeparatorItem {
  separator: true;
}

type SidebarItem = MenuItem | SeparatorItem;

function isSeparator(item: SidebarItem): item is SeparatorItem {
  return "separator" in item;
}

const DashboardIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M3.33 3.33h5.56v5.56H3.33V3.33zm7.78 0h5.56v5.56h-5.56V3.33zm-7.78 7.78h5.56v5.56H3.33v-5.56zm7.78 0h5.56v5.56h-5.56v-5.56z" />
  </svg>
);

const PostsIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M16 3H4c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zM4 5h12v2H4V5zm0 4h5v6H4V9zm7 6V9h5v6h-5z" />
  </svg>
);

const MediaIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M15 3H5c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h10c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-7 10l-2-3 1.5-2L9 10l3-4 4 7H5z" />
  </svg>
);

const PagesIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M15 1H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h10c1.1 0 2-.9 2-2V3c0-1.1-.9-2-2-2zm0 16H5V3h10v14zM6 5h8v2H6V5zm0 4h8v2H6V9zm0 4h5v2H6v-2z" />
  </svg>
);

const CommentsIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M10 2c4.42 0 8 3.58 8 8s-3.58 8-8 8c-1.46 0-2.83-.39-4.01-1.07l-4.01.59.85-3.31C2.31 13.14 2 12.1 2 11c0-4.42 3.58-9 8-9z" />
  </svg>
);

const AppearanceIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M14.48 11.06L7.41 3.99l1.5-1.5c.5-.56 2.57-.87 3.59.15 1.07 1.07 2.76 1.15 3.83.08L17.84 1.2l1.42 1.42-1.52 1.51c-1.07 1.07-.99 2.76.08 3.83 1.02 1.02.71 3.09.15 3.59l-1.5 1.5zM7.41 5.41L2.13 10.7l7.07 7.07 5.28-5.28L7.41 5.41z" />
  </svg>
);

const PluginsIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M13.11 4.36L9.87 7.6 8 5.73l3.24-3.24c.35-.34 1.05-.2 1.56.32.52.51.66 1.21.31 1.55zm-1.45 5.48c-.49-.49-.65-1.18-.31-1.52L14.59 5.08c.34-.34 1.03-.18 1.52.31.5.49.65 1.18.31 1.52l-3.24 3.24c-.34.35-1.03.19-1.52-.31zM9 11l-6.39 6.39c-.39.39-1.02.39-1.41 0l-.2-.2c-.39-.39-.39-1.02 0-1.41L7.39 9.39 4.22 6.22c-.39-.39-.39-1.02 0-1.42l1.06-1.06L9 7.46l3.72-3.72 1.06 1.06c.39.39.39 1.02 0 1.42L10.61 9.39l2.83 2.83-1.07 1.06c-.39.39-1.02.39-1.41 0L9 11z" />
  </svg>
);

const UsersIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M10 9.25c-2.27 0-2.73-3.44-2.73-3.44C7 4.02 7.82 2 9.97 2c2.16 0 2.98 2.02 2.71 3.81 0 0-.41 3.44-2.68 3.44zm0 2.57c-5.42 0-7 3.07-7 3.07v1.08h14v-1.08s-1.58-3.07-7-3.07z" />
  </svg>
);

const ToolsIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M16.68 9.77c-1.34.63-2.72.36-3.61-.54-.18-.18-.31-.39-.42-.6l-2.01 2.01c.21.41.43.9.42 1.42-.04 1.1-.67 2.15-1.72 2.63-2 .91-4.12-.64-3.66-2.72.24-1.07 1.15-1.85 2.23-2.01.56-.08 1.04.05 1.45.25l2.01-2.01c-.21-.11-.42-.24-.6-.42-.89-.89-1.16-2.27-.53-3.61.39-.83 1.1-1.47 1.95-1.76-.1.55-.06 1.14.22 1.68.39.78 1.16 1.25 1.98 1.34-.07.82-.53 1.59-1.3 1.98-.35.18-.72.27-1.08.29l-2.15 2.15c.02.36.11.73.29 1.08.39.78 1.16 1.24 1.98 1.3.09-.82.56-1.59 1.34-1.98.54-.28 1.13-.32 1.68-.22-.29.85-.93 1.56-1.76 1.95z" />
  </svg>
);

const SettingsIcon = () => (
  <svg className="w-5 h-5 fill-current" viewBox="0 0 20 20">
    <path d="M18 16V4c0-.55-.45-1-1-1H4c-.55 0-1 .45-1 1v12c0 .55.45 1 1 1h13c.55 0 1-.45 1-1zM8 11h1c.55 0 1 .45 1 1s-.45 1-1 1H8c-.55 0-1-.45-1-1s.45-1 1-1zm-2-3h8c.55 0 1 .45 1 1s-.45 1-1 1H6c-.55 0-1-.45-1-1s.45-1 1-1zm0-3h8c.55 0 1 .45 1 1s-.45 1-1 1H6c-.55 0-1-.45-1-1s.45-1 1-1z" />
  </svg>
);

const CollapseIcon = ({ collapsed }: { collapsed: boolean }) => (
  <svg
    className={`w-5 h-5 fill-current transition-transform ${collapsed ? "rotate-180" : ""}`}
    viewBox="0 0 20 20"
  >
    <path d="M12 4l-4 6 4 6h-2l-4-6 4-6h2z" />
  </svg>
);

const menuItems: SidebarItem[] = [
  {
    label: "Dashboard",
    icon: <DashboardIcon />,
    href: "/console",
    submenu: [
      { label: "Home", href: "/console" },
      { label: "Updates", href: "/console/updates" },
    ],
  },
  { separator: true },
  {
    label: "Posts",
    icon: <PostsIcon />,
    href: "/console/posts",
    submenu: [
      { label: "All Posts", href: "/console/posts" },
      { label: "Add New Post", href: "/console/posts/new" },
      { label: "Categories", href: "/console/posts/categories" },
      { label: "Tags", href: "/console/posts/tags" },
    ],
  },
  {
    label: "Media",
    icon: <MediaIcon />,
    href: "/console/media",
    submenu: [
      { label: "Library", href: "/console/media" },
      { label: "Add New Media File", href: "/console/media/new" },
    ],
  },
  {
    label: "Pages",
    icon: <PagesIcon />,
    href: "/console/pages",
    submenu: [
      { label: "All Pages", href: "/console/pages" },
      { label: "Add New Page", href: "/console/pages/new" },
    ],
  },
  {
    label: "Comments",
    icon: <CommentsIcon />,
    href: "/console/comments",
  },
  { separator: true },
  {
    label: "Appearance",
    icon: <AppearanceIcon />,
    href: "/console/appearance",
    submenu: [
      { label: "Themes", href: "/console/appearance/themes" },
      { label: "Editor", href: "/console/appearance/editor" },
      { label: "Theme File Editor", href: "/console/appearance/theme-editor" },
    ],
  },
  {
    label: "Plugins",
    icon: <PluginsIcon />,
    href: "/console/plugins",
    submenu: [
      { label: "Installed Plugins", href: "/console/plugins" },
      { label: "Add New Plugin", href: "/console/plugins/new" },
      { label: "Plugin File Editor", href: "/console/plugins/editor" },
    ],
  },
  {
    label: "Users",
    icon: <UsersIcon />,
    href: "/console/users",
    submenu: [
      { label: "All Users", href: "/console/users" },
      { label: "Add New User", href: "/console/users/new" },
      { label: "Profile", href: "/console/profile" },
    ],
  },
  {
    label: "Tools",
    icon: <ToolsIcon />,
    href: "/console/tools",
    submenu: [
      { label: "Available Tools", href: "/console/tools" },
      { label: "Import", href: "/console/tools/import" },
      { label: "Export", href: "/console/tools/export" },
      { label: "Site Health", href: "/console/tools/site-health" },
    ],
  },
  {
    label: "Settings",
    icon: <SettingsIcon />,
    href: "/console/settings",
    submenu: [
      { label: "General", href: "/console/settings" },
      { label: "Writing", href: "/console/settings/writing" },
      { label: "Reading", href: "/console/settings/reading" },
      { label: "Discussion", href: "/console/settings/discussion" },
      { label: "Media", href: "/console/settings/media" },
      { label: "Permalinks", href: "/console/settings/permalinks" },
      { label: "Privacy", href: "/console/settings/privacy" },
    ],
  },
];

export default function AdminSidebar() {
  const pathname = usePathname();
  const [collapsed, setCollapsed] = useState(false);
  const [openMenu, setOpenMenu] = useState<string | null>(null);

  const isActive = (href: string) => pathname === href;
  const isMenuActive = (item: MenuItem) =>
    isActive(item.href) || item.submenu?.some((sub) => isActive(sub.href));

  const handleMenuClick = (label: string) => {
    setOpenMenu(openMenu === label ? null : label);
  };

  return (
    <div
      id="adminmenuwrap"
      className={`fixed top-8 left-0 bottom-0 bg-[#1d2327] text-[#c3c4c7] overflow-y-auto overflow-x-hidden transition-all duration-200 z-[9990] ${
        collapsed ? "w-9" : "w-[160px]"
      }`}
    >
      <ul className="m-0 p-0 list-none">
        {menuItems.map((item, index) => {
          if (isSeparator(item)) {
            return (
              <li key={`sep-${index}`} className="my-0">
                <div className="h-[5px] border-b border-[#393f45]" />
              </li>
            );
          }

          const active = isMenuActive(item);
          const isOpen = openMenu === item.label || active;

          return (
            <li key={item.label} className="relative">
              {/* Main menu item */}
              <Link
                href={item.href}
                onClick={(e) => {
                  if (item.submenu && !collapsed) {
                    e.preventDefault();
                    handleMenuClick(item.label);
                  }
                }}
                className={`flex items-center h-[34px] text-[13px] leading-[34px] no-underline transition-colors ${
                  active
                    ? "bg-[#2271b1] text-white"
                    : "hover:bg-[#2c3338] hover:text-[#72aee6]"
                } ${collapsed ? "justify-center px-0" : "px-2.5 gap-2"}`}
              >
                <span
                  className={`flex-shrink-0 ${
                    active ? "text-white" : "text-[#a7aaad]"
                  }`}
                >
                  {item.icon}
                </span>
                {!collapsed && <span className="truncate">{item.label}</span>}
              </Link>

              {/* Submenu */}
              {item.submenu && isOpen && !collapsed && (
                <ul className="m-0 p-0 list-none bg-[#2c3338]">
                  {item.submenu.map((sub) => (
                    <li key={sub.href}>
                      <Link
                        href={sub.href}
                        className={`block py-1 px-3 pl-[34px] text-[13px] no-underline transition-colors ${
                          isActive(sub.href)
                            ? "text-white font-semibold"
                            : "text-[#c3c4c7] hover:text-[#72aee6]"
                        }`}
                      >
                        {sub.label}
                      </Link>
                    </li>
                  ))}
                </ul>
              )}
            </li>
          );
        })}

        {/* Collapse menu button */}
        <li>
          <button
            onClick={() => setCollapsed(!collapsed)}
            className={`flex items-center w-full h-[34px] text-[13px] leading-[34px] text-[#c3c4c7] hover:text-[#72aee6] hover:bg-[#2c3338] transition-colors border-0 bg-transparent cursor-pointer ${
              collapsed ? "justify-center px-0" : "px-2.5 gap-2"
            }`}
          >
            <CollapseIcon collapsed={collapsed} />
            {!collapsed && <span>Collapse menu</span>}
          </button>
        </li>
      </ul>
    </div>
  );
}
