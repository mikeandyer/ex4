import WPBlockEditor from "@/components/console/WPBlockEditor";

export default function EditPagePage() {
  return (
    <div className="fixed inset-0 z-[99999]">
      <WPBlockEditor
        postType="page"
        title="Sample Page"
        backHref="/console/pages"
      />
    </div>
  );
}
