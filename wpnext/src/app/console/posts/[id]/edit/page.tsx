import WPBlockEditor from "@/components/console/WPBlockEditor";

export default function EditPostPage() {
  return (
    <div className="fixed inset-0 z-[99999]">
      <WPBlockEditor
        postType="post"
        title="Hello world!"
        backHref="/console/posts"
      />
    </div>
  );
}
