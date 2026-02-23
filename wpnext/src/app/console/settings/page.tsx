import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function GeneralSettingsPage() {
  return (
    <div>
      <WPPageHeader title="General Settings" />

      <WPNotice variant="warning" dismissible>
        Settings have been updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            fields: [
              {
                id: "blogname",
                label: "Site Title",
                type: "text",
                value: "My WordPress Site",
              },
              {
                id: "blogdescription",
                label: "Tagline",
                type: "text",
                value: "",
                description: "In a few words, explain what this site is about.",
              },
              {
                id: "siteurl",
                label: "WordPress Address (URL)",
                type: "url",
                value: "http://localhost:3000",
              },
              {
                id: "home",
                label: "Site Address (URL)",
                type: "url",
                value: "http://localhost:3000",
                description:
                  "Enter the address here if you want your site home page to be different from your WordPress installation directory.",
              },
              {
                id: "new_admin_email",
                label: "Administration Email Address",
                type: "email",
                value: "admin@example.com",
                description:
                  "This address is used for admin purposes. If you change this, an email will be sent to your new address to confirm it. The new address will not become active until confirmed.",
              },
              {
                id: "users_can_register",
                label: "Membership",
                type: "checkbox",
                checked: false,
                description: "Anyone can register",
              },
              {
                id: "default_role",
                label: "New User Default Role",
                type: "select",
                value: "subscriber",
                options: [
                  { value: "subscriber", label: "Subscriber" },
                  { value: "contributor", label: "Contributor" },
                  { value: "author", label: "Author" },
                  { value: "editor", label: "Editor" },
                  { value: "administrator", label: "Administrator" },
                ],
              },
              {
                id: "WPLANG",
                label: "Site Language",
                type: "select",
                value: "en_US",
                options: [
                  { value: "en_US", label: "English (United States)" },
                  { value: "es_ES", label: "Español" },
                  { value: "fr_FR", label: "Français" },
                  { value: "de_DE", label: "Deutsch" },
                  { value: "ja", label: "日本語" },
                  { value: "zh_CN", label: "简体中文" },
                  { value: "pt_BR", label: "Português do Brasil" },
                  { value: "ar", label: "العربية" },
                ],
              },
              {
                id: "timezone_string",
                label: "Timezone",
                type: "select",
                value: "UTC+0",
                options: [
                  { value: "UTC-12", label: "UTC-12" },
                  { value: "UTC-11", label: "UTC-11" },
                  { value: "UTC-10", label: "UTC-10" },
                  { value: "UTC-9", label: "UTC-9" },
                  { value: "UTC-8", label: "UTC-8" },
                  { value: "UTC-7", label: "UTC-7" },
                  { value: "UTC-6", label: "UTC-6" },
                  { value: "UTC-5", label: "UTC-5" },
                  { value: "UTC-4", label: "UTC-4" },
                  { value: "UTC-3", label: "UTC-3" },
                  { value: "UTC-2", label: "UTC-2" },
                  { value: "UTC-1", label: "UTC-1" },
                  { value: "UTC+0", label: "UTC+0" },
                  { value: "UTC+1", label: "UTC+1" },
                  { value: "UTC+2", label: "UTC+2" },
                  { value: "UTC+3", label: "UTC+3" },
                  { value: "UTC+4", label: "UTC+4" },
                  { value: "UTC+5", label: "UTC+5" },
                  { value: "UTC+5.5", label: "UTC+5:30" },
                  { value: "UTC+6", label: "UTC+6" },
                  { value: "UTC+7", label: "UTC+7" },
                  { value: "UTC+8", label: "UTC+8" },
                  { value: "UTC+9", label: "UTC+9" },
                  { value: "UTC+9.5", label: "UTC+9:30" },
                  { value: "UTC+10", label: "UTC+10" },
                  { value: "UTC+11", label: "UTC+11" },
                  { value: "UTC+12", label: "UTC+12" },
                ],
                description:
                  "Choose either a city in the same timezone as you or a UTC (Coordinated Universal Time) time offset.",
              },
              {
                id: "date_format",
                label: "Date Format",
                type: "radio",
                value: "F j, Y",
                options: [
                  { value: "F j, Y", label: "February 22, 2026" },
                  { value: "Y-m-d", label: "2026-02-22" },
                  { value: "m/d/Y", label: "02/22/2026" },
                  { value: "d/m/Y", label: "22/02/2026" },
                  { value: "custom", label: "Custom" },
                ],
              },
              {
                id: "time_format",
                label: "Time Format",
                type: "radio",
                value: "g:i a",
                options: [
                  { value: "g:i a", label: "9:15 am" },
                  { value: "g:i A", label: "9:15 AM" },
                  { value: "H:i", label: "09:15" },
                  { value: "custom", label: "Custom" },
                ],
              },
              {
                id: "start_of_week",
                label: "Week Starts On",
                type: "select",
                value: "1",
                options: [
                  { value: "0", label: "Sunday" },
                  { value: "1", label: "Monday" },
                  { value: "2", label: "Tuesday" },
                  { value: "3", label: "Wednesday" },
                  { value: "4", label: "Thursday" },
                  { value: "5", label: "Friday" },
                  { value: "6", label: "Saturday" },
                ],
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
