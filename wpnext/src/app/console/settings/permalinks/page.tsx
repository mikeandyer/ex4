import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function PermalinkSettingsPage() {
  return (
    <div>
      <WPPageHeader title="Permalink Settings" />

      <WPNotice variant="warning" dismissible>
        Permalink structure updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            title: "Permalink Structure",
            fields: [
              {
                id: "permalink_structure",
                label: "Permalink structure",
                type: "radio",
                value: "/%postname%/",
                options: [
                  {
                    value: "",
                    label: "Plain — http://example.com/?p=123",
                  },
                  {
                    value: "/%year%/%monthnum%/%day%/%postname%/",
                    label:
                      "Day and name — http://example.com/2026/02/22/sample-post/",
                  },
                  {
                    value: "/%year%/%monthnum%/%postname%/",
                    label:
                      "Month and name — http://example.com/2026/02/sample-post/",
                  },
                  {
                    value: "/archives/%post_id%",
                    label: "Numeric — http://example.com/archives/123",
                  },
                  {
                    value: "/%postname%/",
                    label: "Post name — http://example.com/sample-post/",
                  },
                  {
                    value: "custom",
                    label: "Custom Structure",
                  },
                ],
              },
              {
                id: "permalink_custom",
                label: "Custom structure",
                type: "text",
                value: "/%postname%/",
                placeholder: "/%year%/%monthnum%/%postname%/",
                description:
                  "Available tags: %year%, %monthnum%, %day%, %hour%, %minute%, %second%, %post_id%, %postname%, %category%, %author%",
              },
            ],
          },
          {
            title: "Optional",
            fields: [
              {
                id: "category_base",
                label: "Category base",
                type: "text",
                value: "",
                placeholder: "category",
                description:
                  "If you like, you may enter a custom structure for your category URL here. For example, using topics as your category base would make your category links like http://example.com/topics/uncategorized/. If you leave it blank the default will be used.",
              },
              {
                id: "tag_base",
                label: "Tag base",
                type: "text",
                value: "",
                placeholder: "tag",
                description:
                  "If you like, you may enter a custom structure for your tag URL here. For example, using topics as your tag base would make your tag links like http://example.com/topics/tag-name/. If you leave it blank the default will be used.",
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
