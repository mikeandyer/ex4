import Link from "next/link";

export default function AdminFooter() {
  return (
    <div id="wpfooter" className="py-2.5 px-5 text-[13px] text-[#50575e]">
      <p className="float-left">
        Thank you for creating with{" "}
        <Link
          href="https://wordpress.org/"
          className="text-[#2271b1] hover:text-[#135e96] no-underline"
        >
          WordPress
        </Link>
        .
      </p>
      <p className="float-right">Version 6.7</p>
      <div className="clear-both" />
    </div>
  );
}
