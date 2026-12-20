import { createElement } from "react";
import { createNavigation } from "next-intl/navigation";
import { routing } from "./routing";

// Lightweight wrappers around Next.js' navigation
// APIs that consider the routing configuration
const nav = createNavigation(routing);
export const { redirect, usePathname, useRouter, getPathname } = nav;

type LinkProps = React.ComponentProps<typeof nav.Link>;
/** Locale-aware link. Viewport prefetch is off: on phones it competed with the page's own files for bandwidth. */
export function Link(props: LinkProps) {
  return createElement(nav.Link, { prefetch: false, ...props });
}
