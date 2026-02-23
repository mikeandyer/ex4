import WPListTable from "@/components/console/WPListTable";
import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";

export default function MediaPage() {
  return (
    <div>
      <WPNotice variant="warning" dismissible>
        <strong>WordPress 6.7.1</strong> is available!{" "}
        <a href="#" className="text-[#2271b1] underline">
          Please update now
        </a>
        .
      </WPNotice>

      <WPPageHeader
        title="Media Library"
        buttonLabel="Add New Media File"
        buttonHref="/console/media/new"
      />

      <WPListTable
        columns={[
          { key: "file", label: "File", primary: true },
          { key: "author", label: "Author" },
          { key: "uploadedTo", label: "Uploaded to" },
          { key: "date", label: "Date" },
        ]}
        rows={[]}
        extraFilters={[
          {
            options: [
              { value: "image", label: "Images" },
              { value: "audio", label: "Audio" },
              { value: "video", label: "Video" },
              { value: "document", label: "Documents" },
              { value: "spreadsheet", label: "Spreadsheets" },
              { value: "unattached", label: "Unattached" },
              { value: "mine", label: "Mine" },
            ],
            defaultLabel: "All media items",
          },
          { options: [], defaultLabel: "All dates" },
        ]}
        searchLabel="Search Media"
        bulkActions={[{ value: "delete", label: "Delete permanently" }]}
        totalItems={0}
      />
    </div>
  );
}
