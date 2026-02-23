import WPBlockEditor from "@/components/console/WPBlockEditor";

export default function NewPagePage() {
  return (
    <div className="fixed inset-0 z-[99999]">
      <WPBlockEditor postType="page" backHref="/console/pages" />
    </div>
  );
}
