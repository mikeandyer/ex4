import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPSettingsForm from "@/components/console/WPSettingsForm";

export default function MediaSettingsPage() {
  return (
    <div>
      <WPPageHeader title="Media Settings" />

      <WPNotice variant="warning" dismissible>
        Settings have been updated successfully.
      </WPNotice>

      <WPSettingsForm
        sections={[
          {
            title: "Image sizes",
            fields: [
              {
                id: "thumbnail_size_w",
                label: "Thumbnail size — Width",
                type: "number",
                value: "150",
              },
              {
                id: "thumbnail_size_h",
                label: "Thumbnail size — Height",
                type: "number",
                value: "150",
              },
              {
                id: "thumbnail_crop",
                label: "Thumbnail cropping",
                type: "checkbox",
                checked: true,
                description:
                  "Crop thumbnail to exact dimensions (normally thumbnails are proportional)",
              },
              {
                id: "medium_size_w",
                label: "Medium size — Max Width",
                type: "number",
                value: "300",
              },
              {
                id: "medium_size_h",
                label: "Medium size — Max Height",
                type: "number",
                value: "300",
              },
              {
                id: "large_size_w",
                label: "Large size — Max Width",
                type: "number",
                value: "1024",
              },
              {
                id: "large_size_h",
                label: "Large size — Max Height",
                type: "number",
                value: "1024",
              },
            ],
          },
          {
            title: "Uploading Files",
            fields: [
              {
                id: "uploads_use_yearmonth_folders",
                label: "Upload organization",
                type: "checkbox",
                checked: true,
                description:
                  "Organize my uploads into month- and year-based folders",
              },
            ],
          },
        ]}
        submitLabel="Save Changes"
      />
    </div>
  );
}
