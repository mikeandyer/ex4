import WPBlockEditor from "@/components/console/WPBlockEditor";

export default function NewPostPage() {
  return (
    <div className="fixed inset-0 z-[99999]">
      <WPBlockEditor postType="post" backHref="/console/posts" />
    </div>
  );
}
