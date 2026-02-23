import Link from "next/link";

interface CardItem {
  id: string;
  title: string;
  thumbnail?: string;
  active?: boolean;
  description?: string;
  actions?: { label: string; href: string }[];
}

interface WPCardGridProps {
  items: CardItem[];
  searchPlaceholder?: string;
  showAddNew?: boolean;
  addNewLabel?: string;
  addNewHref?: string;
}

function CardThumbnail({ item }: { item: CardItem }) {
  if (item.thumbnail) {
    return (
      <div className="aspect-[4/3] bg-[#f0f0f1] overflow-hidden">
        <img
          src={item.thumbnail}
          alt={item.title}
          className="w-full h-full object-cover"
        />
      </div>
    );
  }

  return (
    <div className="aspect-[4/3] bg-[#f0f0f1] overflow-hidden flex items-center justify-center">
      <span className="text-[#c3c4c7] text-[48px] font-light select-none">
        {item.title.charAt(0).toUpperCase()}
      </span>
    </div>
  );
}

function CardInfoBar({ item }: { item: CardItem }) {
  return (
    <div
      className={`px-4 py-3${item.active ? " border-b-4 border-[#2271b1]" : ""}`}
    >
      <div className="flex items-center justify-between gap-2">
        <h3 className="text-[15px] font-semibold text-[#1d2327] truncate">
          {item.active && (
            <span className="font-bold">Active: </span>
          )}
          {item.title}
        </h3>

        {(item.active || item.actions) && (
          <div
            className={`flex items-center gap-1.5 shrink-0${
              item.active ? "" : " opacity-0 group-hover:opacity-100"
            } transition-opacity`}
          >
            {item.actions?.map((action) => (
              <Link
                key={action.label}
                href={action.href}
                className="bg-[#2271b1] text-white text-[13px] px-2.5 py-0.5 rounded-sm hover:bg-[#135e96] transition-colors whitespace-nowrap"
              >
                {action.label}
              </Link>
            ))}
          </div>
        )}
      </div>

      {item.description && (
        <p className="text-[13px] text-[#50575e] mt-1 line-clamp-2">
          {item.description}
        </p>
      )}
    </div>
  );
}

function AddNewCard({
  label,
  href,
}: {
  label: string;
  href: string;
}) {
  return (
    <Link
      href={href}
      className="group/add flex flex-col items-center justify-center border-2 border-dashed border-[#c3c4c7] rounded-sm bg-white hover:border-[#8c8f94] transition-colors"
    >
      <span className="text-[80px] leading-none text-[#c3c4c7] group-hover/add:text-[#8c8f94] transition-colors select-none">
        +
      </span>
      <span className="text-[15px] text-[#c3c4c7] group-hover/add:text-[#8c8f94] transition-colors mt-1">
        {label}
      </span>
    </Link>
  );
}

export default function WPCardGrid({
  items,
  searchPlaceholder = "Search...",
  showAddNew = false,
  addNewLabel = "Add New",
  addNewHref = "#",
}: WPCardGridProps) {
  return (
    <div>
      {/* Search bar */}
      <div className="mb-4 flex justify-end">
        <input
          type="search"
          placeholder={searchPlaceholder}
          className="border border-[#8c8f94] rounded-sm px-2 py-1 text-[13px] w-[200px] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] transition-colors"
        />
      </div>

      {/* Card grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
        {items.map((item) => (
          <div
            key={item.id}
            className="group bg-white border border-[#c3c4c7] rounded-sm overflow-hidden cursor-pointer hover:border-[#8c8f94] transition-colors"
          >
            <CardThumbnail item={item} />
            <CardInfoBar item={item} />
          </div>
        ))}

        {showAddNew && (
          <AddNewCard label={addNewLabel} href={addNewHref} />
        )}
      </div>
    </div>
  );
}
