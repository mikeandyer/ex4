import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function DiscussionSettingsPage() {
  return (
    <div>
      <WPPageHeader title="Discussion Settings" />

      <WPNotice variant="warning" dismissible>
        Settings have been updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            title: "Default post settings",
            fields: [
              {
                id: "default_pingback_flag",
                label: "Default post settings",
                type: "checkbox",
                checked: true,
                description:
                  "Attempt to notify any blogs linked to from the post",
              },
              {
                id: "default_ping_status",
                label: "Pingbacks and trackbacks",
                type: "checkbox",
                checked: true,
                description:
                  "Allow link notifications from other blogs (pingbacks and trackbacks) on new posts",
              },
              {
                id: "default_comment_status",
                label: "Comments on new posts",
                type: "checkbox",
                checked: true,
                description: "Allow people to submit comments on new posts",
              },
            ],
          },
          {
            title: "Other comment settings",
            fields: [
              {
                id: "require_name_email",
                label: "Name and email required",
                type: "checkbox",
                checked: true,
                description: "Comment author must fill out name and email",
              },
              {
                id: "comment_registration",
                label: "Registration required",
                type: "checkbox",
                checked: false,
                description:
                  "Users must be registered and logged in to comment",
              },
              {
                id: "close_comments_for_old_posts",
                label: "Automatically close comments",
                type: "checkbox",
                checked: false,
                description:
                  "Automatically close comments on posts older than 14 days",
              },
              {
                id: "show_comments_cookies_opt_in",
                label: "Cookies opt-in",
                type: "checkbox",
                checked: true,
                description:
                  "Show comments cookies opt-in checkbox, allowing comment author cookies to be set",
              },
              {
                id: "thread_comments",
                label: "Enable threaded comments",
                type: "checkbox",
                checked: true,
                description: "Enable threaded (nested) comments 5 levels deep",
              },
              {
                id: "page_comments",
                label: "Break comments into pages",
                type: "checkbox",
                checked: false,
                description:
                  "Break comments into pages with 50 top level comments per page and the last page displayed by default. Comments should be displayed with the older comments at the top of each page",
              },
            ],
          },
          {
            title: "Email me whenever",
            fields: [
              {
                id: "comments_notify",
                label: "New comment notification",
                type: "checkbox",
                checked: true,
                description: "Anyone posts a comment",
              },
              {
                id: "moderation_notify",
                label: "Moderation notification",
                type: "checkbox",
                checked: true,
                description: "A comment is held for moderation",
              },
            ],
          },
          {
            title: "Before a comment appears",
            fields: [
              {
                id: "comment_moderation",
                label: "Manual approval",
                type: "checkbox",
                checked: false,
                description: "Comment must be manually approved",
              },
              {
                id: "comment_previously_approved",
                label: "Previously approved author",
                type: "checkbox",
                checked: true,
                description:
                  "Comment author must have a previously approved comment",
              },
            ],
          },
          {
            title: "Comment Moderation",
            fields: [
              {
                id: "comment_max_links",
                label: "Maximum links",
                type: "number",
                value: "2",
                description:
                  "Hold a comment in the queue if it contains 2 or more links. (A common characteristic of comment spam is a large number of hyperlinks.)",
              },
              {
                id: "moderation_keys",
                label: "Moderation keys",
                type: "textarea",
                value: "",
                description:
                  "When a comment contains any of these words in its content, author name, URL, email, IP address, or browser user agent string, it will be held in the moderation queue. One word or IP address per line. It will match inside words, so \"press\" will match \"WordPress\".",
              },
            ],
          },
          {
            title: "Disallowed Comment Keys",
            fields: [
              {
                id: "disallowed_keys",
                label: "Disallowed comment keys",
                type: "textarea",
                value: "",
                description:
                  "When a comment contains any of these words in its content, author name, URL, email, IP address, or browser user agent string, it will be put in the Trash. One word or IP address per line. It will match inside words, so \"press\" will match \"WordPress\".",
              },
            ],
          },
          {
            title: "Avatars",
            fields: [
              {
                id: "show_avatars",
                label: "Avatar Display",
                type: "checkbox",
                checked: true,
                description: "Show Avatars",
              },
              {
                id: "avatar_rating",
                label: "Maximum Rating",
                type: "radio",
                value: "G",
                options: [
                  { value: "G", label: "G — Suitable for all audiences" },
                  {
                    value: "PG",
                    label:
                      "PG — Possibly offensive, usually for audiences 13 and above",
                  },
                  {
                    value: "R",
                    label: "R — Intended for adult audiences above 17",
                  },
                  {
                    value: "X",
                    label: "X — Even more mature than above",
                  },
                ],
              },
              {
                id: "avatar_default",
                label: "Default Avatar",
                type: "radio",
                value: "mystery",
                options: [
                  { value: "mystery", label: "Mystery Person" },
                  { value: "blank", label: "Blank" },
                  { value: "gravatar_default", label: "Gravatar Logo" },
                  { value: "identicon", label: "Identicon (Generated)" },
                  { value: "wavatar", label: "Wavatar (Generated)" },
                  { value: "monsterid", label: "MonsterID (Generated)" },
                  { value: "retro", label: "Retro (Generated)" },
                  { value: "robohash", label: "RoboHash (Generated)" },
                ],
                description:
                  "For users without a custom avatar of their own, you can either display a generic logo or a generated one based on their email address.",
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
