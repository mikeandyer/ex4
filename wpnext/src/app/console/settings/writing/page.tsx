import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function WritingSettingsPage() {
  return (
    <div>
      <WPPageHeader title="Writing Settings" />

      <WPNotice variant="warning" dismissible>
        Settings have been updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            fields: [
              {
                id: "default_category",
                label: "Default Post Category",
                type: "select",
                value: "1",
                options: [{ value: "1", label: "Uncategorized" }],
              },
              {
                id: "default_post_format",
                label: "Default Post Format",
                type: "select",
                value: "0",
                options: [
                  { value: "0", label: "Standard" },
                  { value: "aside", label: "Aside" },
                  { value: "chat", label: "Chat" },
                  { value: "gallery", label: "Gallery" },
                  { value: "link", label: "Link" },
                  { value: "image", label: "Image" },
                  { value: "quote", label: "Quote" },
                  { value: "status", label: "Status" },
                  { value: "video", label: "Video" },
                  { value: "audio", label: "Audio" },
                ],
              },
            ],
          },
          {
            title: "Post via email",
            fields: [
              {
                id: "mailserver_url",
                label: "Mail Server",
                type: "text",
                value: "mail.example.com",
                description:
                  "To post to WordPress by email, you must set up a secret email account with POP3 access. Any mail received at this address will be posted, so it is a good idea to keep this address very secret.",
              },
              {
                id: "mailserver_port",
                label: "Port",
                type: "number",
                value: "110",
              },
              {
                id: "mailserver_login",
                label: "Login Name",
                type: "text",
                value: "login@mail.example.com",
              },
              {
                id: "mailserver_pass",
                label: "Password",
                type: "text",
                value: "",
              },
              {
                id: "default_email_category",
                label: "Default Mail Category",
                type: "select",
                value: "1",
                options: [{ value: "1", label: "Uncategorized" }],
              },
            ],
          },
          {
            title: "Update Services",
            fields: [
              {
                id: "ping_sites",
                label: "Update Services",
                type: "textarea",
                value: "http://rpc.pingomatic.com/",
                description:
                  "When you publish a new post, WordPress automatically notifies the following site update services. For more about this, see Update Services on the Codex.",
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
