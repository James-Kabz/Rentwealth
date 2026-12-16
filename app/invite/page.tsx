"use client";

import { useEffect, useState, type FormEvent } from "react";
import { ArrowRight, Building2, CheckCheck, House, KeyRound, LockKeyhole } from "lucide-react";
import { dateLabel, demoMonth, dueDate, money } from "../data";
import { Field } from "../ui";
import { acceptDemoInvitation, activeTenantKey, resolveDemoInvitation, type InviteResult } from "../tenant-invites";

export default function TenantInvite() {
  const [result, setResult] = useState<InviteResult | null>(null);
  const [token, setToken] = useState("");
  const [existing, setExisting] = useState(false);
  const [acceptedHere, setAcceptedHere] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  useEffect(() => {
    const value = new URLSearchParams(location.search).get("token") || "";
    setToken(value);
    try {
      const invite = resolveDemoInvitation(value);
      setResult(invite);
      if (invite.ok && invite.invite.status === "accepted") {
        setExisting(true);
        setAcceptedHere(localStorage.getItem(activeTenantKey) === value);
      }
    } catch { setResult({ ok: false, message: "This preview needs browser storage to open your invitation. Enable it and try again." }); }
  }, []);
  function accept(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); setBusy(true); setError("");
    try { location.assign(acceptDemoInvitation(token)); }
    catch (e) { setError(e instanceof Error ? e.message : "The invitation couldn’t be accepted. Try opening it again."); setBusy(false); }
  }
  const rent = result?.ok ? result.workspace.charges.find(c => c.lease === result.lease.id && c.month === demoMonth && c.type === "Rent") : undefined;
  return <div className="tenantInvitePage"><header className="inviteTop"><a className="brand" href="/screens/"><span className="brandMark"><House size={21} /></span>RentWealth<span className="brandDot">.</span></a><span className="demoBadge">Tenant invitation · Demo</span></header>
    {!result ? <main className="inviteLoading" role="status">Opening your invitation…</main> : !result.ok ? <main className="inviteUnavailable card"><span className="metricIcon violet"><KeyRound size={24} /></span><h1>Let’s get you a fresh invite.</h1><p>{result.message}</p><a href="/screens/" className="btn secondary">Back to RentWealth</a><small>Preview only · No account or rent details have been changed.</small></main> : <main className="inviteLayout">
      <section className="inviteHome"><span className="eyebrow">YOUR HOME IS ALREADY SET UP</span><h1>Welcome home,<br /><em>{result.lease.tenant.split(" ")[0]}.</em></h1><p>{result.workspace.name} has invited you to your tenant portal. Your home and rent details are ready.</p>
        <article className="assignedHome card"><div className="assignedHomeTitle"><span className="metricIcon violet"><Building2 size={24} /></span><div><h2>{result.property.name}</h2><p>{result.property.location}</p></div><span className="flatTag">Assigned</span></div><div className="assignedUnit"><span>YOUR HOME</span><strong>Unit {result.unit.name}</strong><p>{result.unit.type}</p></div><dl><dt>Monthly rent</dt><dd>{money(result.lease.rent)}</dd><dt>Rent due</dt><dd>{rent ? dateLabel(dueDate(result.workspace,rent)) : `Day ${result.workspace.settings.dueDay} of each month`}</dd><dt>Lease starts</dt><dd>{dateLabel(result.lease.start)}</dd></dl><footer><CheckCheck size={17} /> Your landlord has assigned these details.</footer></article>
        <div className="inviteBenefit"><LockKeyhole size={19} /><p>One place to see your rent, pay in portions and download receipts.</p></div>
      </section>
      <section className="inviteAccount card"><span className="stepEyebrow">ONE LAST THING</span><h2>{acceptedHere ? "You’re already connected." : existing ? "Sign in to your home." : "Accept your invitation."}</h2><p className="inviteIntro">{acceptedHere ? "Your invitation has been accepted. Open your rent dashboard to continue." : existing ? "Use your existing account to accept this invitation." : "Set a password and go straight to your rent dashboard."}</p><div className="inviteIdentity"><strong>{result.lease.tenant}</strong><span>{result.lease.email}</span></div>
        <div className="inviteHomeInline"><House size={19}/><div><strong>{result.property.name} · {result.unit.name}</strong><span>{result.unit.type} · {money(result.lease.rent)} / month</span></div></div>
        {acceptedHere ? <a className="btn primary inviteSubmit" href={`/?portal=${encodeURIComponent(token)}`}>Open my rent dashboard <ArrowRight size={17}/></a> : <form onSubmit={accept} className="inviteForm"><Field label={existing ? "Password" : "Create password"} hint="At least 8 characters."><input type="password" name="password" required minLength={8} autoComplete={existing ? "current-password" : "new-password"} placeholder={existing ? "Your password" : "Create a password"} /></Field>{error && <p className="formError" role="alert">{error}</p>}<button className="btn primary inviteSubmit" disabled={busy}>{busy ? "Opening your home…" : existing ? "Sign in & accept invitation" : "Accept invitation & open my home"}<ArrowRight size={17}/></button><button className="textButton inviteAccountSwitch" type="button" onClick={() => setExisting(!existing)}>{existing ? "New here? Create your account" : "Already have an account? Sign in"}</button></form>}
        <p className="inviteNoSetup"><CheckCheck size={16}/> Your property, unit and rent are already filled in.</p><small className="invitePreviewNote">Interactive preview. No email is sent or real account created. Passwords are not saved.</small>
      </section>
    </main>}
  </div>;
}
