import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPProfileForm from "@/components/console/WPProfileForm";

export default function EditUserPage() {
  return (
    <div>
      <WPPageHeader title="Edit User" />

      <div className="my-4">
        <WPNotice variant="warning" dismissible>
          User updated.
        </WPNotice>
      </div>

      <WPProfileForm
        mode="edit-user"
        userData={{
          username: "johndoe",
          firstName: "John",
          lastName: "Doe",
          nickname: "johndoe",
          email: "john@example.com",
          website: "https://johndoe.com",
          bio: "Just another WordPress user.",
        }}
      />
    </div>
  );
}
