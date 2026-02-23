"use client";

import React, { useState, useMemo } from "react";

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

interface StatusFilter {
  label: string;
  count: number;
  active?: boolean;
}

interface Column {
  key: string;
  label: string;
  sortable?: boolean;
  primary?: boolean;
  width?: string;
}

interface RowAction {
  label: string;
  href?: string;
  className?: string;
}

interface Row {
  id: string;
  cells: Record<string, React.ReactNode>;
  actions?: RowAction[];
}

interface ExtraFilter {
  options: { value: string; label: string }[];
  defaultLabel: string;
}

interface WPListTableProps {
  statusFilters?: StatusFilter[];
  columns: Column[];
  rows: Row[];
  extraFilters?: ExtraFilter[];
  searchLabel?: string;
  bulkActions?: { value: string; label: string }[];
  totalItems: number;
  itemsPerPage?: number;
}

// ---------------------------------------------------------------------------
// Sub-components
// ---------------------------------------------------------------------------

function StatusFilterTabs({ filters }: { filters: StatusFilter[] }) {
  return (
    <ul className="m-0 flex list-none flex-wrap gap-0 p-0 text-[13px] text-[#50575e]">
      {filters.map((f, i) => (
        <li key={f.label} className="m-0 inline-block p-0">
          {f.active ? (
            <span className="font-semibold text-[#1d2327]">
              {f.label}{" "}
              <span className="font-normal text-[#50575e]">({f.count})</span>
            </span>
          ) : (
            <a
              href="#"
              className="text-[#2271b1] no-underline hover:text-[#135e96]"
            >
              {f.label}{" "}
              <span className="text-[#50575e]">({f.count})</span>
            </a>
          )}
          {i < filters.length - 1 && (
            <span className="mx-1 text-[#a7aaad]">|</span>
          )}
        </li>
      ))}
    </ul>
  );
}

function BulkActionsGroup({
  bulkActions,
  id,
}: {
  bulkActions: { value: string; label: string }[];
  id: string;
}) {
  return (
    <div className="flex items-center gap-1">
      <select
        id={id}
        className="h-7 rounded-sm border border-[#8c8f94] bg-white px-1 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
        defaultValue=""
      >
        <option value="">Bulk actions</option>
        {bulkActions.map((a) => (
          <option key={a.value} value={a.value}>
            {a.label}
          </option>
        ))}
      </select>
      <button
        type="button"
        className="h-7 cursor-pointer rounded-sm border border-[#2271b1] bg-transparent px-2 text-[13px] text-[#2271b1] hover:bg-[#f0f0f1]"
      >
        Apply
      </button>
    </div>
  );
}

function ExtraFiltersGroup({ filters }: { filters: ExtraFilter[] }) {
  return (
    <>
      {filters.map((f, i) => (
        <select
          key={i}
          className="h-7 rounded-sm border border-[#8c8f94] bg-white px-1 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
          defaultValue=""
        >
          <option value="">{f.defaultLabel}</option>
          {f.options.map((o) => (
            <option key={o.value} value={o.value}>
              {o.label}
            </option>
          ))}
        </select>
      ))}
      <button
        type="button"
        className="h-7 cursor-pointer rounded-sm border border-[#2271b1] bg-transparent px-2 text-[13px] text-[#2271b1] hover:bg-[#f0f0f1]"
      >
        Filter
      </button>
    </>
  );
}

function SearchBox({ label }: { label: string }) {
  return (
    <div className="flex items-center gap-1">
      <label className="sr-only" htmlFor="list-table-search">
        {label}
      </label>
      <input
        id="list-table-search"
        type="search"
        className="h-7 w-[200px] rounded-sm border border-[#8c8f94] bg-white px-2 text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
      />
      <button
        type="button"
        className="h-7 cursor-pointer rounded-sm border border-[#2271b1] bg-transparent px-2 text-[13px] text-[#2271b1] hover:bg-[#f0f0f1]"
      >
        {label}
      </button>
    </div>
  );
}

function Pagination({
  totalItems,
  totalPages,
  currentPage,
  onPageChange,
}: {
  totalItems: number;
  totalPages: number;
  currentPage: number;
  onPageChange: (page: number) => void;
}) {
  return (
    <div className="flex items-center gap-1 text-[13px] text-[#50575e]">
      <span className="mr-0.5">
        {totalItems} {totalItems === 1 ? "item" : "items"}
      </span>

      {/* First page */}
      <button
        type="button"
        disabled={currentPage <= 1}
        onClick={() => onPageChange(1)}
        className="inline-flex h-7 w-7 cursor-pointer items-center justify-center rounded-sm border border-[#8c8f94] bg-transparent text-[13px] text-[#2271b1] hover:bg-[#f0f0f1] disabled:cursor-default disabled:text-[#a7aaad] disabled:hover:bg-transparent"
        aria-label="First page"
      >
        &laquo;
      </button>

      {/* Prev page */}
      <button
        type="button"
        disabled={currentPage <= 1}
        onClick={() => onPageChange(Math.max(1, currentPage - 1))}
        className="inline-flex h-7 w-7 cursor-pointer items-center justify-center rounded-sm border border-[#8c8f94] bg-transparent text-[13px] text-[#2271b1] hover:bg-[#f0f0f1] disabled:cursor-default disabled:text-[#a7aaad] disabled:hover:bg-transparent"
        aria-label="Previous page"
      >
        &lsaquo;
      </button>

      {/* Page input */}
      <span className="flex items-center gap-1">
        <input
          type="text"
          className="h-7 w-[50px] rounded-sm border border-[#8c8f94] bg-white px-1 text-center text-[13px] text-[#2c3338] outline-none focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1]"
          value={currentPage}
          onChange={(e) => {
            const val = parseInt(e.target.value, 10);
            if (!isNaN(val) && val >= 1 && val <= totalPages) {
              onPageChange(val);
            }
          }}
          aria-label="Current page"
        />
        <span>of {totalPages}</span>
      </span>

      {/* Next page */}
      <button
        type="button"
        disabled={currentPage >= totalPages}
        onClick={() => onPageChange(Math.min(totalPages, currentPage + 1))}
        className="inline-flex h-7 w-7 cursor-pointer items-center justify-center rounded-sm border border-[#8c8f94] bg-transparent text-[13px] text-[#2271b1] hover:bg-[#f0f0f1] disabled:cursor-default disabled:text-[#a7aaad] disabled:hover:bg-transparent"
        aria-label="Next page"
      >
        &rsaquo;
      </button>

      {/* Last page */}
      <button
        type="button"
        disabled={currentPage >= totalPages}
        onClick={() => onPageChange(totalPages)}
        className="inline-flex h-7 w-7 cursor-pointer items-center justify-center rounded-sm border border-[#8c8f94] bg-transparent text-[13px] text-[#2271b1] hover:bg-[#f0f0f1] disabled:cursor-default disabled:text-[#a7aaad] disabled:hover:bg-transparent"
        aria-label="Last page"
      >
        &raquo;
      </button>
    </div>
  );
}

// ---------------------------------------------------------------------------
// Main component
// ---------------------------------------------------------------------------

export default function WPListTable({
  statusFilters,
  columns,
  rows,
  extraFilters,
  searchLabel = "Search",
  bulkActions = [{ value: "trash", label: "Move to Trash" }],
  totalItems,
  itemsPerPage = 20,
}: WPListTableProps) {
  const [hoveredRowId, setHoveredRowId] = useState<string | null>(null);
  const [selectedRows, setSelectedRows] = useState<Set<string>>(new Set());
  const [currentPage, setCurrentPage] = useState(1);

  const totalPages = useMemo(
    () => Math.max(1, Math.ceil(totalItems / itemsPerPage)),
    [totalItems, itemsPerPage],
  );

  const allSelected =
    rows.length > 0 && rows.every((r) => selectedRows.has(r.id));

  function toggleAll() {
    if (allSelected) {
      setSelectedRows(new Set());
    } else {
      setSelectedRows(new Set(rows.map((r) => r.id)));
    }
  }

  function toggleRow(id: string) {
    setSelectedRows((prev) => {
      const next = new Set(prev);
      if (next.has(id)) {
        next.delete(id);
      } else {
        next.add(id);
      }
      return next;
    });
  }

  // Find the primary column key (for bold/link styling)
  const primaryKey = columns.find((c) => c.primary)?.key;

  return (
    <div className="wp-list-table-wrapper">
      {/* ---- Status filter tabs ---- */}
      {statusFilters && statusFilters.length > 0 && (
        <div className="mb-2">
          <StatusFilterTabs filters={statusFilters} />
        </div>
      )}

      {/* ---- Top toolbar ---- */}
      <div className="mb-1 flex flex-wrap items-center justify-between gap-2 py-1">
        <div className="flex flex-wrap items-center gap-2">
          <BulkActionsGroup bulkActions={bulkActions} id="bulk-action-top" />
          {extraFilters && extraFilters.length > 0 && (
            <ExtraFiltersGroup filters={extraFilters} />
          )}
        </div>
        <SearchBox label={searchLabel} />
      </div>

      {/* ---- Table ---- */}
      <table className="w-full border-collapse text-[13px]">
        {/* Column groups */}
        <colgroup>
          <col style={{ width: "35px" }} />
          {columns.map((col) => (
            <col
              key={col.key}
              style={col.width ? { width: col.width } : undefined}
            />
          ))}
        </colgroup>

        {/* Thead */}
        <thead>
          <tr>
            {/* Checkbox header */}
            <th
              scope="col"
              className="border-b border-[#c3c4c7] px-2 py-1.5 text-left"
            >
              <input
                type="checkbox"
                className="cursor-pointer"
                checked={allSelected}
                onChange={toggleAll}
                aria-label="Select all"
              />
            </th>
            {columns.map((col) => (
              <th
                key={col.key}
                scope="col"
                className={[
                  "border-b border-[#c3c4c7] px-2 py-1.5 text-left text-[13px] font-semibold text-[#1d2327]",
                  col.sortable ? "cursor-pointer select-none" : "",
                ].join(" ")}
              >
                <span className="inline-flex items-center gap-0.5">
                  {col.label}
                  {col.sortable && (
                    <span className="inline-flex flex-col text-[9px] leading-[8px] text-[#a7aaad]">
                      <span>&#x25B4;</span>
                      <span>&#x25BE;</span>
                    </span>
                  )}
                </span>
              </th>
            ))}
          </tr>
        </thead>

        {/* Tbody */}
        <tbody>
          {rows.length === 0 && (
            <tr>
              <td
                colSpan={columns.length + 1}
                className="px-2 py-4 text-center text-[13px] text-[#50575e]"
              >
                No items found.
              </td>
            </tr>
          )}
          {rows.map((row) => {
            const isHovered = hoveredRowId === row.id;
            return (
              <tr
                key={row.id}
                className={[
                  "group border-b border-[#f0f0f1]",
                  isHovered ? "bg-[#f6f7f7]" : "",
                ].join(" ")}
                onMouseEnter={() => setHoveredRowId(row.id)}
                onMouseLeave={() => setHoveredRowId(null)}
              >
                {/* Row checkbox */}
                <td className="px-2 py-2 align-top">
                  <input
                    type="checkbox"
                    className="cursor-pointer"
                    checked={selectedRows.has(row.id)}
                    onChange={() => toggleRow(row.id)}
                    aria-label={`Select item ${row.id}`}
                  />
                </td>
                {columns.map((col) => {
                  const isPrimary = col.key === primaryKey;
                  return (
                    <td
                      key={col.key}
                      className={[
                        "px-2 py-2 align-top text-[13px]",
                        isPrimary
                          ? "font-semibold text-[#2271b1]"
                          : "text-[#50575e]",
                      ].join(" ")}
                    >
                      <div>
                        {isPrimary ? (
                          <a
                            href="#"
                            className="text-[#2271b1] no-underline hover:text-[#135e96]"
                          >
                            {row.cells[col.key]}
                          </a>
                        ) : (
                          row.cells[col.key]
                        )}
                      </div>

                      {/* Row actions — only shown under the primary column */}
                      {isPrimary && row.actions && row.actions.length > 0 && (
                        <div
                          className={[
                            "mt-0.5 text-[13px] leading-[20px]",
                            isHovered
                              ? "visible opacity-100"
                              : "invisible opacity-0",
                          ].join(" ")}
                        >
                          {row.actions.map((action, ai) => (
                            <React.Fragment key={action.label}>
                              <a
                                href={action.href ?? "#"}
                                className={[
                                  "no-underline hover:underline",
                                  action.className
                                    ? action.className
                                    : "text-[#2271b1]",
                                ].join(" ")}
                              >
                                {action.label}
                              </a>
                              {ai < (row.actions?.length ?? 0) - 1 && (
                                <span className="mx-1 text-[#a7aaad]">|</span>
                              )}
                            </React.Fragment>
                          ))}
                        </div>
                      )}
                    </td>
                  );
                })}
              </tr>
            );
          })}
        </tbody>

        {/* Tfoot — mirrors thead */}
        <tfoot>
          <tr>
            <th
              scope="col"
              className="border-t border-[#c3c4c7] px-2 py-1.5 text-left"
            >
              <input
                type="checkbox"
                className="cursor-pointer"
                checked={allSelected}
                onChange={toggleAll}
                aria-label="Select all"
              />
            </th>
            {columns.map((col) => (
              <th
                key={col.key}
                scope="col"
                className={[
                  "border-t border-[#c3c4c7] px-2 py-1.5 text-left text-[13px] font-semibold text-[#1d2327]",
                  col.sortable ? "cursor-pointer select-none" : "",
                ].join(" ")}
              >
                <span className="inline-flex items-center gap-0.5">
                  {col.label}
                  {col.sortable && (
                    <span className="inline-flex flex-col text-[9px] leading-[8px] text-[#a7aaad]">
                      <span>&#x25B4;</span>
                      <span>&#x25BE;</span>
                    </span>
                  )}
                </span>
              </th>
            ))}
          </tr>
        </tfoot>
      </table>

      {/* ---- Bottom toolbar ---- */}
      <div className="mt-1 flex flex-wrap items-center justify-between gap-2 py-1">
        <div className="flex flex-wrap items-center gap-2">
          <BulkActionsGroup
            bulkActions={bulkActions}
            id="bulk-action-bottom"
          />
        </div>
        <Pagination
          totalItems={totalItems}
          totalPages={totalPages}
          currentPage={currentPage}
          onPageChange={setCurrentPage}
        />
      </div>
    </div>
  );
}
