import { pic } from "@/helpers/pic";
import { Link } from "@/i18n/navigation";

/** "الرئيسية / المقالات / …" — a [href, label] pair is a link, a string is the current page. */
export function Crumb({ trail, className = "inf-crumb" }: { trail: (string | [string, string])[]; className?: string }) {
  return (
    <div className={className}>
      {trail.map((x, i) => (
        <span key={i} style={{ display: "contents" }}>
          {i > 0 && " / "}
          {typeof x === "string" ? (
            x
          ) : (
            <Link className="b" href={x[0]}>
              {x[1]}
            </Link>
          )}
        </span>
      ))}
    </div>
  );
}

/** Dark cover of the prototype's info pages. */
export function InfCover({
  label,
  title,
  desc,
  img,
  children,
}: {
  label: string;
  title: string;
  desc?: string | null;
  img: string;
  children?: React.ReactNode;
}) {
  return (
    <div className="inf-cover">
      <div className="inf-copy">
        <b className="eyebrow">{label}</b>
        <h1>{title}</h1>
        {desc && <p>{desc}</p>}
        {children && <div className="row">{children}</div>}
      </div>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img {...pic(img, "big", true)} alt="" />
    </div>
  );
}
