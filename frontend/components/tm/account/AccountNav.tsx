"use client";
import { useTranslations } from "next-intl";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import { useAuthContext } from "@/providers/AuthProvider";
import { Confirm } from "./bits";

const LINKS = [
  ["/profile/orders", "orders"],
  ["/profile/reservation", "bookings"],
  ["/profile/address", "addresses"],
  ["/profile/settings", "settings"],
] as const;

/** Sub-navigation of the signed-in account pages. */
export default function AccountNav() {
  const t = useTranslations("profile");
  const ta = useTranslations("auth");
  const tm = useTranslations("tm.account");
  const pathname = usePathname();
  const router = useRouter();
  const { logout } = useAuthContext();
  return (
    <nav className="tabs ac-nav" aria-label={tm("home")}>
      <Link className="b" href="/profile">
        {tm("home")}
      </Link>
      {LINKS.map(([href, key]) => (
        <Link key={href} className={`b${pathname.startsWith(href) ? " active" : ""}`} aria-current={pathname === href ? "page" : undefined} href={href}>
          {t(key)}
        </Link>
      ))}
      <Confirm
        className="ac-out"
        label={t("logout")}
        title={ta("logoutTitle")}
        text={ta("logoutWarning")}
        yes={ta("logoutConfirm")}
        no={ta("logoutCancel")}
        onYes={async () => {
          logout();
          router.push("/");
        }}
      />
    </nav>
  );
}
