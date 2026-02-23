interface FieldOption {
  value: string;
  label: string;
}

interface SettingsField {
  id: string;
  label: string;
  type:
    | "text"
    | "textarea"
    | "select"
    | "checkbox"
    | "radio"
    | "url"
    | "email"
    | "number";
  value?: string;
  placeholder?: string;
  description?: string;
  options?: FieldOption[];
  checked?: boolean;
  disabled?: boolean;
}

interface SettingsSection {
  title?: string;
  fields: SettingsField[];
}

interface WPSettingsFormProps {
  sections: SettingsSection[];
  submitLabel?: string;
}

function FieldDescription({ text }: { text: string }) {
  return <p className="text-[13px] text-[#646970] mt-1">{text}</p>;
}

function renderField(field: SettingsField) {
  const inputClasses =
    "w-[25rem] max-w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]";

  switch (field.type) {
    case "text":
    case "url":
    case "email":
      return (
        <>
          <input
            type={field.type}
            id={field.id}
            name={field.id}
            defaultValue={field.value ?? ""}
            placeholder={field.placeholder}
            disabled={field.disabled}
            className={inputClasses}
          />
          {field.description && <FieldDescription text={field.description} />}
        </>
      );

    case "number":
      return (
        <>
          <input
            type="number"
            id={field.id}
            name={field.id}
            defaultValue={field.value ?? ""}
            placeholder={field.placeholder}
            disabled={field.disabled}
            className="w-[70px] max-w-full border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]"
          />
          {field.description && <FieldDescription text={field.description} />}
        </>
      );

    case "textarea":
      return (
        <>
          <textarea
            id={field.id}
            name={field.id}
            defaultValue={field.value ?? ""}
            placeholder={field.placeholder}
            disabled={field.disabled}
            rows={5}
            className={inputClasses}
          />
          {field.description && <FieldDescription text={field.description} />}
        </>
      );

    case "select":
      return (
        <>
          <select
            id={field.id}
            name={field.id}
            defaultValue={field.value}
            disabled={field.disabled}
            className="border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px]"
          >
            {field.options?.map((option) => (
              <option key={option.value} value={option.value}>
                {option.label}
              </option>
            ))}
          </select>
          {field.description && <FieldDescription text={field.description} />}
        </>
      );

    case "checkbox":
      return (
        <>
          <label htmlFor={field.id} className="inline-flex items-center gap-1.5">
            <input
              type="checkbox"
              id={field.id}
              name={field.id}
              defaultChecked={field.checked ?? false}
              disabled={field.disabled}
            />
            {field.description && (
              <span className="text-[13px] text-[#1d2327]">
                {field.description}
              </span>
            )}
          </label>
        </>
      );

    case "radio":
      return (
        <>
          <fieldset>
            {field.options?.map((option) => (
              <label
                key={option.value}
                className="flex items-center gap-1.5 mb-1 text-[13px] text-[#1d2327]"
              >
                <input
                  type="radio"
                  name={field.id}
                  value={option.value}
                  defaultChecked={field.value === option.value}
                  disabled={field.disabled}
                />
                {option.label}
              </label>
            ))}
          </fieldset>
          {field.description && <FieldDescription text={field.description} />}
        </>
      );

    default:
      return null;
  }
}

export default function WPSettingsForm({
  sections,
  submitLabel = "Save Changes",
}: WPSettingsFormProps) {
  return (
    <form>
      {sections.map((section, sectionIndex) => (
        <div key={sectionIndex}>
          {section.title && (
            <h2 className="text-[23px] font-normal text-[#1d2327] leading-[1.3] pb-2">
              {section.title}
            </h2>
          )}
          <table className="w-full border-collapse">
            <tbody>
              {section.fields.map((field) => (
                <tr key={field.id}>
                  <th
                    scope="row"
                    className="text-left align-top py-4 px-2.5 text-[14px] font-semibold text-[#1d2327] w-[200px] leading-[1.3]"
                  >
                    <label htmlFor={field.id}>{field.label}</label>
                  </th>
                  <td className="py-4 px-2.5 text-[13px]">
                    {renderField(field)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ))}

      <p className="mt-4">
        <button
          type="submit"
          className="bg-[#2271b1] text-white text-[13px] px-3 py-1.5 rounded-sm border-0 cursor-pointer hover:bg-[#135e96]"
        >
          {submitLabel}
        </button>
      </p>
    </form>
  );
}
