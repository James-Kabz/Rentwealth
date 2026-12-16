"use client";

import { useEffect, useState } from "react";
import { Building2, CalendarDays, ChartNoAxesColumnIncreasing, Check, CircleAlert, Download, House, KeyRound, Plus, ReceiptText, Users, Wallet } from "lucide-react";
import { Avatar, Badge, Empty, Select } from "./ui";
import { PaginatedRows } from "./pagination";
import { activeLease, balance, chargeStatus, csv, dateLabel, money, overdue, paid, unitFor, type Payment, type Workspace } from "./data";

export const compact = (n: number) => Intl.NumberFormat("en-KE", { notation: "compact", maximumFractionDigits: 1 }).format(n);
const monthName = (m: string) => dateLabel(m, { month: "long", year: "numeric" });

export function PaymentsTable({ workspace: w, payments, onPayment, filterKey }: { workspace: Workspace; payments: Payment[]; onPayment: (p: Payment) => void; filterKey?: string }) {
  if (!payments.length) return <Empty title="No payments to show">Payments appear here as they come in.</Empty>;
  return <PaginatedRows rows={payments} label="Payments" resetKey={filterKey ?? payments.map(p=>p.id).join("|")}>{visibleRows => <div className="tableScroll"><table><thead><tr><th>Tenant / payer</th><th>Unit</th><th>Method</th><th>Date</th><th>Status</th><th className="alignRight">Amount</th></tr></thead>
    <tbody>{visibleRows.map((p, i) => {
      const { lease, unit } = unitFor(w, p.lease);
      const name = lease?.tenant ?? p.payer;
      return <tr key={p.id}><td><button className="person tableLink" onClick={() => onPayment(p)}><Avatar name={name} index={i} /><span><b>{name}</b><small>{p.id}</small></span></button></td><td>{unit?.name ?? "Unassigned"}</td><td>{p.method}</td><td>{dateLabel(p.date, { month: "short", day: "numeric" })}</td><td><Badge value={p.state === "Confirmed" && !p.lease ? "Unmatched" : p.state} /></td><td className="alignRight amount">{money(p.amount)}</td></tr>;
    })}</tbody></table></div>}</PaginatedRows>;
}

export function Overview({ workspace: w, month, setMonth, onPayment, onAssign, onSetup, onExplore, go }: {
  workspace: Workspace; month: string; setMonth: (m: string) => void; onPayment: (p: Payment) => void; onAssign: () => void; onSetup: (kind: "property" | "unit" | "assign") => void; onExplore: () => void; go: (section: string) => void;
}) {
  if (!w.leases.length) return <WelcomeOverview workspace={w} onSetup={onSetup} onExplore={onExplore} />;
  const charges = w.charges.filter(c => c.month === month && c.type === "Rent");
  const expected = charges.reduce((sum, c) => sum + c.amount, 0);
  const collected = charges.reduce((sum, c) => sum + paid(w, c.id), 0);
  const remaining = charges.reduce((sum, c) => sum + balance(w, c), 0);
  const arrears = charges.reduce((sum, c) => sum + overdue(w, c), 0);
  const occupied = w.units.filter(u => activeLease(w, u.id)).length;
  const rate = expected ? Math.round(100 * collected / expected) : 0;
  const periods = [...new Set([...w.charges.map(c => c.month), month])].filter(m => m <= month).sort().slice(-6);
  const history = periods.map(date => {
    const rent = w.charges.filter(c => c.month === date && c.type === "Rent");
    return { month: date, billed: rent.reduce((sum, c) => sum + c.amount, 0), paid: rent.reduce((sum, c) => sum + paid(w, c.id), 0) };
  });
  const scale = Math.max(100000, Math.ceil(Math.max(0, ...history.map(m => m.billed)) / 100000) * 100000);
  const statuses = [
    { name: "Paid in full", value: charges.filter(c => chargeStatus(w, c) === "Paid").length, color: "full" },
    { name: "Part paid", value: charges.filter(c => chargeStatus(w, c) === "Part paid").length, color: "partial" },
    { name: "Overdue", value: charges.filter(c => chargeStatus(w, c) === "Overdue").length, color: "late" },
    { name: "Unpaid", value: charges.filter(c => chargeStatus(w, c) === "Unpaid").length, color: "open" },
  ];
  const recent = w.payments.filter(p => p.date.startsWith(month)).sort((a, b) => b.date.localeCompare(a.date)).slice(0, 5);
  const metrics = [
    { label: "Rent billed", value: expected, icon: ReceiptText, tone: "violet", hint: `${charges.length} rent invoices` },
    { label: "Collected", value: collected, icon: Wallet, tone: "mint", hint: `${rate}% of rent billed` },
    { label: "Outstanding", value: remaining, icon: ChartNoAxesColumnIncreasing, tone: "gold", hint: "Remaining rent balance" },
    { label: "Overdue", value: arrears, icon: CircleAlert, tone: "rose", hint: `${statuses[2].value} ${statuses[2].value === 1 ? "lease needs" : "leases need"} follow-up` },
  ];
  function exportRent() {
    csv("rentwealth-rent-" + month, [["Tenant", "Property", "Unit", "Billed", "Paid", "Balance", "Overdue"], ...charges.map(c => {
      const { lease, property, unit } = unitFor(w, c.lease);
      return [lease?.tenant ?? "", property?.name ?? "", unit?.name ?? "", c.amount, paid(w, c.id), balance(w, c), overdue(w, c)];
    })]);
  }
  return <>
    <div className="pageHead">
      <div><h1>Collections overview</h1><p>Track rent, payment progress, and occupancy across your portfolio.</p></div>
      <div className="headActions"><div className="period"><CalendarDays size={16} /><Select aria-label="Reporting month" value={month} onChange={e => setMonth(e.target.value)}>{[...new Set([...w.charges.map(c => c.month), month])].sort().reverse().map(m => <option key={m} value={m}>{monthName(m)}</option>)}</Select></div><button className="btn secondary" onClick={exportRent}><Download size={16} /> Export</button></div>
    </div>
    <section className="hero" aria-label="Portfolio summary">
      <div className="heroArt" aria-hidden="true"><i /><i /><i /><i /><i /></div>
      <div className="heroCopy">
        <div className="heroDate"><span />{monthName(month)} collections</div>
        <h2>Your portfolio, at a glance.</h2>
        <p>{w.properties.length} {w.properties.length === 1 ? "property" : "properties"} <span>·</span> {w.units.length} {w.units.length === 1 ? "unit" : "units"} <span>·</span> {occupied} occupied</p>
      </div>
      <button className="btn heroButton" onClick={onAssign}><Plus size={18} /> Assign tenant</button>
    </section>
    <section aria-label="Rent totals" className="metricGrid">{metrics.map(({ label, value, icon: Icon, tone, hint }) =>
      <article className="metric card" key={label}><div className="metricTop"><span className={`metricIcon ${tone}`}><Icon size={18} strokeWidth={1.8} /></span><h2>{label}</h2></div><div className="metricValue"><span>KES</span> {value.toLocaleString("en-KE")}</div><p>{hint}</p></article>)}
    </section>
    <div className="overviewGrid">
      <section className="card chartCard">
        <div className="cardHead"><div><h2>Collection trend</h2><p>Billed rent and confirmed payments by month</p></div><span className="flatTag">{history.length} {history.length === 1 ? "month" : "months"}</span></div>
        <div className="chartLegend"><span><i className="legendPaid" /> Collected</span><span><i className="legendBilled" /> Billed</span></div>
        <div className="chart" role="img" aria-label={history.map(m => `${monthName(m.month)} billed ${money(m.billed)}, collected ${money(m.paid)}`).join(". ")}>
          <div className="chartAxis" aria-hidden="true">{[1, .75, .5, .25, 0].map(p => <span key={p}>{compact(scale * p)}</span>)}</div>
          <div className="chartGraph" aria-hidden="true">
            <div className="chartLines"><i /><i /><i /><i /><i /></div>
            {history.map(m => <div className="barGroup" key={m.month}><div className="barPair" title={`${monthName(m.month)} · ${money(m.paid)} collected of ${money(m.billed)} billed`}><i style={{ height: `${100 * m.paid / scale}%` }} className="barPaid" /><i style={{ height: `${100 * m.billed / scale}%` }} className="barBilled" /></div><span>{dateLabel(m.month, { month: "short" })}</span></div>)}
          </div>
        </div>
      </section>
      <section className="card progressCard">
        <div className="cardHead"><div><h2>Rent status</h2><p>{monthName(month)} lease balances</p></div><span className="metricIcon violet"><House size={17} /></span></div>
        <div className="statusBar" aria-hidden="true">{statuses.filter(s => s.value).map(s => <i className={s.color} key={s.name} style={{ flex: s.value }} />)}</div>
        <ul className="statusList">{statuses.map(s => <li key={s.name}><i className={s.color} /><span>{s.name}</span><strong>{s.value}</strong></li>)}</ul>
        <button className="textButton" onClick={() => go("invoices")}>View rent ledger</button>
      </section>
    </div>
    <section className="card recent">
      <div className="cardHead"><div><h2>Recent payments</h2><p>Latest digital transactions for {monthName(month)}</p></div><button className="btn secondary" onClick={() => go("payments")}>View all payments</button></div>
      <PaymentsTable workspace={w} payments={recent} onPayment={onPayment} />
    </section>
  </>;
}

function WelcomeOverview({ workspace: w, onSetup, onExplore }: {
  workspace: Workspace; onSetup: (kind: "property" | "unit" | "assign") => void; onExplore: () => void;
}) {
  const [snoozed, setSnoozed] = useState(false);
  const tipsKey = `rentwealth-setup-later-${w.id}`;
  useEffect(() => {
    try { setSnoozed(localStorage.getItem(tipsKey) === "yes"); } catch { setSnoozed(false); }
  }, [tipsKey]);
  function doLater() {
    setSnoozed(true);
    try { localStorage.setItem(tipsKey, "yes"); } catch { /* Still works for this visit. */ }
  }
  const tasks = [
    { title: "Add a property", copy: "Start with a building or a single rental.", icon: Building2, kind: "property" as const, done: w.properties.length > 0, enabled: true },
    { title: "Add your units", copy: "Set each unit’s layout and monthly rent.", icon: KeyRound, kind: "unit" as const, done: w.units.length > 0, enabled: w.properties.length > 0 },
    { title: "Invite a tenant", copy: "Assign their home and agreed rent.", icon: Users, kind: "assign" as const, done: w.leases.length > 0, enabled: w.units.length > 0 },
  ];
  return <>
    <div className="pageHead"><div><h1>Your workspace is ready.</h1><p>You’re in. Add your property details whenever you’re ready.</p></div><button className="btn secondary" onClick={onExplore}>Explore a sample workspace</button></div>
    <section className="metricGrid welcomeMetrics" aria-label="Your workspace totals">
      {[{ title: "Properties", value: w.properties.length, icon: Building2 }, { title: "Units", value: w.units.length, icon: KeyRound }, { title: "Tenants", value: w.leases.length, icon: Users }, { title: "Rent collected", value: "KES 0", icon: Wallet }].map(({title,value,icon:Icon}) => <article className="card metric" key={title}><div className="metricTop"><span className="metricIcon violet"><Icon size={18} /></span><h2>{title}</h2></div><div className="metricValue">{value}</div></article>)}
    </section>
    {!snoozed ? <section className="card welcomeSetup" aria-labelledby="optional-setup-title"><header><div><span className="optionalLabel">OPTIONAL · AT YOUR PACE</span><h2 id="optional-setup-title">Make this workspace yours.</h2><p>Start with a property. You can pause here and return any time.</p></div><button className="textButton" onClick={doLater}>Do this later</button></header><div className="setupTasks">{tasks.map(({title,copy,icon:Icon,kind,done,enabled},index) => <article className={`setupTask ${done ? "complete" : ""}`} key={kind}><span className="setupTaskIcon">{done ? <Check size={19} /> : <Icon size={20} />}</span><small>{done ? "Done" : `0${index+1}`}</small><h3>{title}</h3><p>{copy}</p><button className={`btn ${enabled && !done ? "primary" : "secondary"}`} disabled={!enabled || done} onClick={() => onSetup(kind)}>{done ? "Added" : title}</button>{!enabled && <small>{kind === "unit" ? "Available after adding a property" : "Available after adding a unit"}</small>}</article>)}</div></section> : <div className="setupLater" role="status"><Check size={17} /><p>You can pick this up later. Properties, units and tenants are available in the sidebar.</p><button className="textButton" onClick={() => { setSnoozed(false); try { localStorage.removeItem(tipsKey); } catch { /* Session-only display is available. */ } }}>Show setup tips</button></div>}
    <section className="card welcomeEmpty"><span className="welcomeEmptyIcon"><House size={29} /></span><h2>Your rent dashboard starts here.</h2><p>Your units, tenants and payment activity will appear as you add them.</p><button className="btn secondary" onClick={() => onSetup("property")}><Plus size={16} /> Add a property</button></section>
  </>;
}
