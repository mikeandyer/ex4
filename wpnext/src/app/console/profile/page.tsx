import WPPageHeader from "@/components/console/WPPageHeader";
import WPNotice from "@/components/console/WPNotice";
import WPProfileForm from "@/components/console/WPProfileForm";

export default function ProfilePage() {
  return (
    <div>
      <WPPageHeader title="Profile" />

      <div className="my-4">
        <WPNotice variant="warning" dismissible>
          Profile updated.
        </WPNotice>
      </div>

      <WPProfileForm
        mode="profile"
        userData={{
          username: "admin",
          firstName: "",
          lastName: "",
          nickname: "admin",
          email: "admin@example.com",
          website: "http://localhost:8080",
          bio: "",
        }}
      />
    </div>
  );
}
