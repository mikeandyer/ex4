import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPProfileForm from "@/components/console/WPProfileForm";

export default function AddNewUserPage() {
  return (
    <div>
      <WPPageHeader title="Add New User" />

      <div className="my-4">
        <WPNotice variant="warning" dismissible>
          Fill in the form to add a new user to your site.
        </WPNotice>
      </div>

      <WPProfileForm mode="add-new" />
    </div>
  );
}
