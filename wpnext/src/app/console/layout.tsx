import AdminTopBar from "@/components/console/AdminTopBar";
import AdminSidebar from "@/components/console/AdminSidebar";
import AdminFooter from "@/components/console/AdminFooter";

export default function ConsoleLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="min-h-screen bg-[#f0f0f1]">
      <AdminTopBar />
      <AdminSidebar />

      {/* Main content area */}
      <div id="wpcontent" className="pl-[160px] pt-8">
        <div id="wpbody" className="px-5 pt-5 pb-16">
          {children}
        </div>
        <AdminFooter />
      </div>
    </div>
  );
}
