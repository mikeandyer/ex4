interface WPProfileFormProps {
  mode: "profile" | "edit-user" | "add-new";
  userData?: {
    username?: string;
    firstName?: string;
    lastName?: string;
    nickname?: string;
    email?: string;
    website?: string;
    bio?: string;
  };
}

const COLOR_SCHEMES = [
  {
    name: "Default",
    value: "fresh",
    colors: ["#1d2327", "#2c3338", "#2271b1", "#72aee6"],
  },
  {
    name: "Light",
    value: "light",
    colors: ["#e5e5e5", "#999999", "#d64e07", "#04a4cc"],
  },
  {
    name: "Modern",
    value: "modern",
    colors: ["#1e1e1e", "#3858e9", "#3858e9", "#33f078"],
  },
  {
    name: "Blue",
    value: "blue",
    colors: ["#096484", "#4796b3", "#52accc", "#74b6ce"],
  },
  {
    name: "Coffee",
    value: "coffee",
    colors: ["#46403c", "#59524c", "#c7a589", "#9ea476"],
  },
  {
    name: "Ectoplasm",
    value: "ectoplasm",
    colors: ["#413256", "#523f6d", "#a3b745", "#d46f15"],
  },
  {
    name: "Midnight",
    value: "midnight",
    colors: ["#25282b", "#363b3f", "#69a8bb", "#e14d43"],
  },
  {
    name: "Ocean",
    value: "ocean",
    colors: ["#627c83", "#738e96", "#9ebaa0", "#aa9d88"],
  },
  {
    name: "Sunrise",
    value: "sunrise",
    colors: ["#b43c38", "#cf4944", "#dd823b", "#ccaf0b"],
  },
];

function SectionHeading({ children }: { children: React.ReactNode }) {
  return (
    <h2 className="text-[1.3em] font-normal text-[#1d2327] border-b border-[#c3c4c7] pb-2 mb-0 mt-6">
      {children}
    </h2>
  );
}

function FormRow({
  label,
  htmlFor,
  required,
  children,
}: {
  label: string;
  htmlFor?: string;
  required?: boolean;
  children: React.ReactNode;
}) {
  return (
    <tr>
      <th
        scope="row"
        className="text-left align-top py-4 px-2.5 text-[14px] font-semibold text-[#1d2327] w-[200px]"
      >
        <label htmlFor={htmlFor}>
          {label}
          {required && <span className="text-[#d63638]"> *</span>}
        </label>
      </th>
      <td className="py-4 px-2.5 text-[13px]">{children}</td>
    </tr>
  );
}

function FieldDescription({ text }: { text: string }) {
  return <p className="text-[13px] text-[#646970] mt-1">{text}</p>;
}

const INPUT_CLASSES =
  "w-[25rem] max-w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]";

export default function WPProfileForm({
  mode,
  userData,
}: WPProfileFormProps) {
  const defaults = {
    username: userData?.username ?? (mode === "add-new" ? "" : "admin"),
    firstName: userData?.firstName ?? "",
    lastName: userData?.lastName ?? "",
    nickname: userData?.nickname ?? (mode === "add-new" ? "" : "admin"),
    email: userData?.email ?? (mode === "add-new" ? "" : "admin@example.com"),
    website:
      userData?.website ?? (mode === "add-new" ? "" : "http://localhost:8080"),
    bio: userData?.bio ?? "",
  };

  return (
    <form method="post" id="your-profile">
      {/* ── Personal Options ── */}
      <SectionHeading>Personal Options</SectionHeading>
      <table className="w-full border-collapse">
        <tbody>
          <FormRow label="Syntax Highlighting" htmlFor="syntax_highlighting">
            <label className="flex items-start gap-2">
              <input
                type="checkbox"
                id="syntax_highlighting"
                name="syntax_highlighting"
                className="mt-0.5"
              />
              <span>Disable syntax highlighting when editing code</span>
            </label>
          </FormRow>

          <FormRow label="Administration Color Scheme">
            <fieldset>
              <legend className="sr-only">Administration Color Scheme</legend>
              <div className="flex flex-wrap gap-x-3 gap-y-2">
                {COLOR_SCHEMES.map((scheme, idx) => (
                  <label
                    key={scheme.value}
                    className="flex items-center gap-2 cursor-pointer min-w-[130px]"
                  >
                    <input
                      type="radio"
                      name="admin_color"
                      value={scheme.value}
                      defaultChecked={idx === 0}
                    />
                    <div>
                      <div className="text-[13px] mb-0.5">{scheme.name}</div>
                      <div className="flex">
                        {scheme.colors.map((color, i) => (
                          <span
                            key={i}
                            className="w-6 h-6 inline-block"
                            style={{ backgroundColor: color }}
                          />
                        ))}
                      </div>
                    </div>
                  </label>
                ))}
              </div>
            </fieldset>
          </FormRow>

          <FormRow label="Keyboard Shortcuts" htmlFor="keyboard_shortcuts">
            <label className="flex items-start gap-2">
              <input
                type="checkbox"
                id="keyboard_shortcuts"
                name="keyboard_shortcuts"
                className="mt-0.5"
              />
              <span>Enable keyboard shortcuts for comment moderation.</span>
            </label>
            <FieldDescription text="Keyboard shortcuts are enabled when JavaScript is enabled in your browser." />
          </FormRow>

          <FormRow label="Toolbar" htmlFor="admin_bar_front">
            <label className="flex items-start gap-2">
              <input
                type="checkbox"
                id="admin_bar_front"
                name="admin_bar_front"
                defaultChecked
                className="mt-0.5"
              />
              <span>Show Toolbar when viewing site</span>
            </label>
          </FormRow>

          <FormRow label="Language" htmlFor="locale">
            <select id="locale" name="locale" className={INPUT_CLASSES}>
              <option value="">Site Default</option>
              <option value="en_US">English (United States)</option>
              <option value="es_ES">Español</option>
              <option value="fr_FR">Français</option>
              <option value="de_DE">Deutsch</option>
              <option value="ja">日本語</option>
              <option value="zh_TW">繁體中文</option>
            </select>
          </FormRow>
        </tbody>
      </table>

      {/* ── Name ── */}
      <SectionHeading>Name</SectionHeading>
      <table className="w-full border-collapse">
        <tbody>
          <FormRow label="Username" htmlFor="user_login">
            <input
              type="text"
              id="user_login"
              name="user_login"
              defaultValue={defaults.username}
              disabled={mode !== "add-new"}
              className={`${INPUT_CLASSES} ${mode !== "add-new" ? "bg-[#f0f0f1] text-[#50575e]" : ""}`}
            />
            {mode !== "add-new" && (
              <FieldDescription text="Usernames cannot be changed." />
            )}
          </FormRow>

          <FormRow label="First Name" htmlFor="first_name">
            <input
              type="text"
              id="first_name"
              name="first_name"
              defaultValue={defaults.firstName}
              className={INPUT_CLASSES}
            />
          </FormRow>

          <FormRow label="Last Name" htmlFor="last_name">
            <input
              type="text"
              id="last_name"
              name="last_name"
              defaultValue={defaults.lastName}
              className={INPUT_CLASSES}
            />
          </FormRow>

          <FormRow label="Nickname" htmlFor="nickname" required>
            <input
              type="text"
              id="nickname"
              name="nickname"
              defaultValue={defaults.nickname}
              className={INPUT_CLASSES}
            />
          </FormRow>

          <FormRow label="Display name publicly as" htmlFor="display_name">
            <select
              id="display_name"
              name="display_name"
              className={INPUT_CLASSES}
            >
              <option value="admin">{defaults.username || "admin"}</option>
              {defaults.firstName && (
                <option value={defaults.firstName}>{defaults.firstName}</option>
              )}
              {defaults.lastName && (
                <option value={defaults.lastName}>{defaults.lastName}</option>
              )}
              {defaults.firstName && defaults.lastName && (
                <>
                  <option
                    value={`${defaults.firstName} ${defaults.lastName}`}
                  >
                    {defaults.firstName} {defaults.lastName}
                  </option>
                  <option
                    value={`${defaults.lastName} ${defaults.firstName}`}
                  >
                    {defaults.lastName} {defaults.firstName}
                  </option>
                </>
              )}
              {defaults.nickname &&
                defaults.nickname !== defaults.username && (
                  <option value={defaults.nickname}>{defaults.nickname}</option>
                )}
            </select>
          </FormRow>
        </tbody>
      </table>

      {/* ── Contact Info ── */}
      <SectionHeading>Contact Info</SectionHeading>
      <table className="w-full border-collapse">
        <tbody>
          <FormRow label="Email" htmlFor="email" required>
            <input
              type="email"
              id="email"
              name="email"
              defaultValue={defaults.email}
              className={INPUT_CLASSES}
            />
            <FieldDescription text="If you change this, an email will be sent at your new address to confirm it. The new address will not become active until confirmed." />
          </FormRow>

          <FormRow label="Website" htmlFor="url">
            <input
              type="url"
              id="url"
              name="url"
              defaultValue={defaults.website}
              className={INPUT_CLASSES}
            />
          </FormRow>
        </tbody>
      </table>

      {/* ── About Yourself ── */}
      <SectionHeading>About Yourself</SectionHeading>
      <table className="w-full border-collapse">
        <tbody>
          <FormRow label="Biographical Info" htmlFor="description">
            <textarea
              id="description"
              name="description"
              rows={5}
              defaultValue={defaults.bio}
              className={`${INPUT_CLASSES} block`}
            />
            <FieldDescription text="Share a little biographical information to fill out your profile. This may be shown publicly." />
          </FormRow>

          <FormRow label="Profile Picture">
            <div className="flex items-start gap-3">
              <div className="w-20 h-20 bg-[#c3c4c7] rounded-full flex-shrink-0" />
              <div className="text-[13px] text-[#50575e] pt-1">
                <p>
                  You can change your profile picture on{" "}
                  <a
                    href="https://en.gravatar.com/"
                    target="_blank"
                    rel="noopener noreferrer"
                    className="text-[#2271b1] hover:text-[#135e96] hover:underline"
                  >
                    Gravatar
                  </a>
                  .
                </p>
              </div>
            </div>
          </FormRow>
        </tbody>
      </table>

      {/* ── Account Management ── */}
      {mode !== "add-new" && (
        <>
          <SectionHeading>Account Management</SectionHeading>
          <table className="w-full border-collapse">
            <tbody>
              <FormRow label="New Password">
                <button
                  type="button"
                  className="border border-[#2271b1] text-[#2271b1] bg-transparent text-[13px] px-3 py-1.5 rounded-sm hover:bg-[#f6f7f7] cursor-pointer"
                >
                  Set New Password
                </button>
              </FormRow>

              <FormRow label="Sessions">
                <button
                  type="button"
                  className="border border-[#2271b1] text-[#2271b1] bg-transparent text-[13px] px-3 py-1.5 rounded-sm hover:bg-[#f6f7f7] cursor-pointer"
                >
                  Log Out Everywhere Else
                </button>
                <FieldDescription text="Did you lose your phone or leave your account logged in at a public computer? You can log out everywhere else, and stay logged in here." />
              </FormRow>
            </tbody>
          </table>
        </>
      )}

      {/* ── Application Passwords ── */}
      {mode !== "add-new" && (
        <>
          <SectionHeading>Application Passwords</SectionHeading>
          <div className="mt-4 text-[13px] text-[#50575e] leading-relaxed">
            <p>
              Application passwords allow authentication via non-interactive
              systems, such as XML-RPC or the REST API, without providing your
              actual password. Application passwords can be easily revoked. They
              cannot be used for traditional logins to your website.
            </p>
            <p className="mt-3 p-3 bg-[#fcf9e8] border border-[#dba617] text-[#50575e] rounded-sm">
              Your website appears to use a non-HTTPS URL. Application passwords
              require HTTPS for secure operation. Please update your site URL to
              use HTTPS, or application passwords may not work as expected.
            </p>
          </div>
          <table className="w-full border-collapse mt-2">
            <tbody>
              <FormRow label="New Application Password Name" htmlFor="app_password_name">
                <div className="flex items-center gap-2">
                  <input
                    type="text"
                    id="app_password_name"
                    name="app_password_name"
                    className={INPUT_CLASSES}
                    placeholder=""
                  />
                  <button
                    type="button"
                    className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border border-[#2271b1] hover:bg-[#135e96] cursor-pointer whitespace-nowrap"
                  >
                    Add New Application Password
                  </button>
                </div>
              </FormRow>
            </tbody>
          </table>
        </>
      )}

      {/* ── Submit ── */}
      <div className="mt-6 mb-8">
        <button
          type="submit"
          className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border border-[#2271b1] hover:bg-[#135e96] cursor-pointer"
        >
          {mode === "add-new" ? "Add New User" : "Update Profile"}
        </button>
      </div>
    </form>
  );
}
