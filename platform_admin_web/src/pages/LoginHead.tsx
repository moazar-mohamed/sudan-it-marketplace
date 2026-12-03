/**
 * The top of the sign-in cards, as on the company panel, sictm.net and the
 * technician portal: the logo, the title and a short line in one row.
 */
export function LoginHead({ title, subtitle }: { title: string; subtitle: string }) {
  return (
    <div className="login__head">
      <span className="login__logo">
        <img src="/icon-192.png" alt="" />
      </span>
      <div>
        <h1>{title}</h1>
        <p className="muted">{subtitle}</p>
      </div>
    </div>
  );
}
