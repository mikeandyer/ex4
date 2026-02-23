import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function ReadingSettingsPage() {
  return (
    <div>
      <WPPageHeader title="Reading Settings" />

      <WPNotice variant="warning" dismissible>
        Settings have been updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            fields: [
              {
                id: "show_on_front",
                label: "Your homepage displays",
                type: "radio",
                value: "posts",
                options: [
                  { value: "posts", label: "Your latest posts" },
                  { value: "page", label: "A static page (select below)" },
                ],
              },
              {
                id: "page_on_front",
                label: "Homepage",
                type: "select",
                value: "0",
                options: [
                  { value: "0", label: "— Select —" },
                  { value: "2", label: "Sample Page" },
                ],
                description: "Select the page to display as your homepage.",
              },
              {
                id: "page_for_posts",
                label: "Posts page",
                type: "select",
                value: "0",
                options: [
                  { value: "0", label: "— Select —" },
                  { value: "2", label: "Sample Page" },
                ],
                description: "Select the page to display your blog posts.",
              },
              {
                id: "posts_per_page",
                label: "Blog pages show at most",
                type: "number",
                value: "10",
                description: "posts",
              },
              {
                id: "posts_per_rss",
                label: "Syndication feeds show the most recent",
                type: "number",
                value: "10",
                description: "items",
              },
              {
                id: "rss_use_excerpt",
                label: "For each post in a feed, include",
                type: "radio",
                value: "0",
                options: [
                  { value: "0", label: "Full text" },
                  { value: "1", label: "Summary" },
                ],
              },
              {
                id: "blog_public",
                label: "Search engine visibility",
                type: "checkbox",
                checked: false,
                description:
                  "Discourage search engines from indexing this site. It is up to search engines to honor this request.",
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
