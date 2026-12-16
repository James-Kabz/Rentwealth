"use client";

import { useState, type FormEvent } from "react";
import { ArrowRight, Building2, CheckCheck, House, LockKeyhole, Wallet } from "lucide-react";
import { Field } from "../ui";
import { createDemoWorkspace } from "../onboarding";

export default function Start() {
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  function register(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const name = String(new FormData(event.currentTarget).get("name") || "").trim();
    if (!name) { setError("Enter your name to continue."); return; }
    setError("");
    setSubmitting(true);
    try {
      const id = createDemoWorkspace(name);
      location.assign(`/?workspace=${encodeURIComponent(id)}&welcome=1`);
    } catch {
      setError("The preview couldn’t save your workspace. Enable browser storage or explore the sample workspace.");
      setSubmitting(false);
    }
  }

  return <div className="setupShell quickSignup">
    <aside className="setupStory">
      <a className="brand setupBrand" href="/screens/"><span className="brandMark"><House size={21} /></span>RentWealth<span className="brandDot">.</span></a>
      <div className="storyBody"><span className="eyebrow">RENT, AT YOUR PACE.</span><h1>A simpler way<br />to collect rent.<br /><em>Every portion counts.</em></h1><p>One place for your properties, your tenants, and every payment along the way.</p>
        <div className="storyPayment"><div><span className="storyIcon"><Building2 size={22} /></span><span><strong>Acacia Heights · B-04</strong><small>December rent · 2 bedroom</small></span><span className="storyTag">Part paid</span></div><b>KES 35,000<span>monthly rent</span></b><div className="storyTrack"><i /></div><footer><span>KES 18,000 paid</span><strong>KES 17,000 left</strong></footer></div>
        <div className="storyBenefits"><span><CheckCheck size={18} /> Flexible portions</span><span><LockKeyhole size={17} /> Cashless payments</span><span><Wallet size={17} /> Clear balances</span></div>
      </div><small className="setupDisclaimer">Client pilot · Sample data · No live payments</small>
    </aside>
    <main className="setupMain">
      <header><a href="/screens/">← All pilot screens</a><span>Just looking? <a href="/?screen=overview">Explore the demo</a></span></header>
      <div className="signupBody"><form className="setupForm" onSubmit={register}>
        <span className="stepEyebrow">LET’S GET YOU STARTED</span>
        <h2>Create your account.</h2>
        <p className="setupIntro">Just the essentials. Add properties and tenants whenever you’re ready.</p>
        <Field label="Full name"><input name="name" required autoComplete="name" maxLength={80} placeholder="Your full name" /></Field>
        <Field label="Email address"><input name="email" required type="email" autoComplete="username" placeholder="you@example.com" /></Field>
        <Field label="Password" hint="At least 8 characters."><input name="password" required type="password" minLength={8} autoComplete="new-password" placeholder="Create a password" /></Field>
        {error && <p className="formError" role="alert">{error}</p>}
        <button className="btn primary signupSubmit" disabled={submitting} type="submit">{submitting ? "Opening your workspace…" : "Create account"}<ArrowRight size={17} /></button>
        <p className="signupReassurance"><CheckCheck size={16} /> Your dashboard opens right away. Set up the rest later.</p>
        <p className="setupFoot">Interactive preview only. No real account is created.</p>
      </form></div>
    </main>
  </div>;
}
