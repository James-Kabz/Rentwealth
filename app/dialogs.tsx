"use client";

import { useState, type FormEvent } from "react";
import { ArrowLeftRight, Building2, CircleAlert, CheckCheck, Download, KeyRound, Link2, ReceiptText, Search, Smartphone } from "lucide-react";
import { allocate, applyCredit, balance, dateLabel, demoDate, demoMonth, dueDate, kinds, leaseCredit, money, newRent, overdue, paid, receipt, uid, unitFor, type Charge, type ChargeKind, type Lease, type Payment, type PaymentState, type Workspace } from "./data";
import { Badge, Empty, Field, Modal, Select } from "./ui";
import { copyPayLink, PaymentSummary, type Action, type Update } from "./screens";
import { createDemoInvitation } from "./tenant-invites";

import { assertProperty, eligible } from "./verification-data";
import { useVerifications } from "./verification-screens";

type DialogProps = { w: Workspace; action: Action; open: (a: Action) => void; close: () => void; change: Update; go: (s: string) => void; context: "landlord" | "tenant" | "guest"; reset: () => void };

const text = (form: FormData, name: string) => String(form.get(name) ?? "").trim();
const value = (form: FormData, name: string) => Number(text(form, name));
const dateMonth = (date: string) => date.slice(0, 7);

export function DemoDialog(props: DialogProps) {
  const { w, action, open, close, change, go, context, reset } = props;
  const { kind, id } = action;

  if (kind === "assign") return <Assign {...props} />;
  if (kind === "pay") {
    const charge = w.charges.find(c => c.id === id);
    return charge ? <Pay key={charge.id} {...props} charge={charge} /> : null;
  }
  if (kind === "payment") {
    const payment = w.payments.find(p => p.id === id);
    return payment ? <PaymentDetail key={payment.id} {...props} payment={payment} /> : null;
  }
  if (kind === "lease") {
    const lease = w.leases.find(l => l.id === id);
    return lease ? <LeaseDetail key={lease.id} {...props} lease={lease} /> : null;
  }
  if (kind === "search") return <SearchDialog w={w} close={close} open={open} go={go} />;
  if (kind === "plan") {
    const lease = w.leases.find(l => l.id === id);
    const charge = w.charges.find(c => c.lease === id && c.month === demoMonth && c.type === "Rent");
    return lease && charge ? <Plan {...props} lease={lease} charge={charge} /> : null;
  }
  if (kind === "reset") return <Modal title="Reset demo data?" description="This restores the sample workspaces and removes changes saved in this browser." onClose={close}><div className="modalButtons"><button className="btn secondary" onClick={close}>Cancel</button><button className="btn danger" onClick={reset}>Reset demo</button></div></Modal>;

  if (kind === "remind") {
    const charge = w.charges.find(c => c.id === id);
    if (!charge) return null;
    const { lease, unit } = unitFor(w, charge.lease);
    return <Modal title="Preview rent reminder" description="This records the reminder in the demo activity. No message is sent." onClose={close}><div className="messagePreview">Hi {lease?.tenant.split(" ")[0]}, the overdue rent for Unit {unit?.name} for {dateLabel(charge.month, { month: "long", year: "numeric" })} is {money(overdue(w, charge))}. Review your balance or make a digital payment in the tenant portal.</div><div className="modalButtons"><button className="btn secondary" onClick={close}>Cancel</button><button className="btn primary" onClick={() => { change(current => current, `Simulated reminder for ${lease?.tenant} · ${money(overdue(w, charge))}`); close(); }}>Record demo reminder</button></div></Modal>;
  }
  if (context !== "landlord") return null;

  if (kind === "property") return <Form title="Add property" description="Create a building before adding its rentable units." close={close} label="Add property" submit={data => {
    const name = text(data, "name"), location = text(data, "location");
    if (!name || !location) return "Enter a property name and location.";
    if (w.properties.some(p => p.name.toLowerCase() === name.toLowerCase())) return "A property with this name already exists.";
    change(current => ({ ...current, properties: [...current.properties, { id: uid("PROP"), name, location }] }), `Added ${name}.`);
    close();
  }}><Field label="Property name"><input name="name" required autoFocus placeholder="e.g. Riverside Court" /></Field><Field label="Location"><input name="location" required placeholder="e.g. Kileleshwa, Nairobi" /></Field></Form>;

  if (kind === "unit") {
    const editing = w.units.find(u => u.id === id);
    if (!w.properties.length) return <Modal title="Add a property first" description="Every unit belongs to a property." onClose={close}><div className="modalButtons"><button className="btn primary" onClick={() => open({ kind: "property" })}>Add property</button></div></Modal>;
    return <Form title={editing ? "Edit unit" : "Add unit"} close={close} label={editing ? "Save unit" : "Add unit"} submit={data => {
      const name = text(data, "name"), property = text(data, "property"), type = text(data, "type"), rent = value(data, "rent");
      if (!name || !type || !property || !Number.isInteger(rent) || rent <= 0) return "Enter the unit details and a valid rent amount.";
      if (w.units.some(u => u.id !== id && u.property === property && u.name.toLowerCase() === name.toLowerCase())) return "This property already has a unit with that name.";
      const unit = { id: editing?.id ?? uid("UNIT"), property, name, type, rent, maintenance: data.has("maintenance") };
      change(current => ({ ...current, units: editing ? current.units.map(u => u.id === id ? unit : u) : [...current.units, unit] }), `${editing ? "Updated" : "Added"} Unit ${name}.`);
      close();
    }}><Field label="Property"><Select name="property" defaultValue={editing?.property}>{w.properties.map(p => <option value={p.id} key={p.id}>{p.name}</option>)}</Select></Field><Field label="Unit name"><input name="name" required placeholder="e.g. B-10" defaultValue={editing?.name} /></Field><Field label="Unit type"><input name="type" list="unit-types" required placeholder="e.g. 1 bedroom" defaultValue={editing?.type} /><datalist id="unit-types">{[...new Set(["Studio", "1 bedroom", "2 bedroom", "3 bedroom", "Room", "Bed", "Commercial unit", ...w.units.map(u => u.type)])].map(type => <option key={type}>{type}</option>)}</datalist></Field><Field label="Monthly asking rent (KES)"><input name="rent" type="number" min={1} required defaultValue={editing?.rent} /></Field><label className="check"><input name="maintenance" type="checkbox" defaultChecked={editing?.maintenance} /> Hold for maintenance</label></Form>;
  }

  if (kind === "charge") {
    if (!w.leases.length) return <Modal title="Assign a tenant first" description="Charges are billed against the lease." onClose={close}><div className="modalButtons"><button className="btn primary" onClick={() => open({ kind: "assign" })}>Assign tenant</button></div></Modal>;
    return <Form title="Add charge" description="Create a separate line item for a tenant’s lease." close={close} label="Add charge" submit={data => {
      const lease = text(data, "lease"), type = text(data, "type") as ChargeKind, amount = value(data, "amount"), due = text(data, "due"), month = text(data, "month"), note = text(data, "note");
      if (!lease || !month || !due || amount <= 0 || !Number.isInteger(amount)) return "Enter a valid charge amount, billing month, and due date.";
      if (type === "Rent" && w.charges.some(c => c.lease === lease && c.month === month && c.type === "Rent")) return "Rent is already billed for this lease and month.";
      const charge = { id: uid("INV"), lease, type, amount, due, month, note };
      change(current => ({ ...current, charges: [...current.charges, charge] }), `Added ${money(amount)} ${type.toLowerCase()} charge.`);
      close();
    }}><Field label="Lease"><Select name="lease" defaultValue={id}>{w.leases.map(l => <option key={l.id} value={l.id}>{l.tenant} · {unitFor(w, l.id).unit?.name}</option>)}</Select></Field>
    <Field label="Charge type"><Select name="type" defaultValue="Utilities">{kinds.map(k => <option key={k}>{k}</option>)}</Select></Field><Field label="Amount (KES)"><input name="amount" required type="number" min={1} /></Field>
    <div className="splitFields"><Field label="Billing month"><input name="month" required type="month" defaultValue={demoMonth} /></Field><Field label="Due date"><input name="due" required type="date" defaultValue="2026-12-15" /></Field></div><Field label="Description (optional)"><input name="note" placeholder="e.g. Water bill" /></Field></Form>;
  }

  return null;
}

function Form({ title, description, close, label, submit, children }: { title: string; description?: string; close: () => void; label: string; submit: (data: FormData) => string | void; children: React.ReactNode }) {
  const [error, setError] = useState("");
  return <Modal title={title} description={description} onClose={close}>
    <form className="modalForm" onSubmit={e => { e.preventDefault(); setError(submit(new FormData(e.currentTarget)) ?? ""); }}>
      {children}
      {error && <p className="formError" role="alert"><CircleAlert size={16} />{error}</p>}
      <div className="modalButtons"><button className="btn secondary" type="button" onClick={close}>Cancel</button><button className="btn primary" type="submit">{label}</button></div>
    </form>
  </Modal>;
}

function Assign({ w, action, change, close, open }: DialogProps) {
  const [createdInvite, setCreatedInvite] = useState<{url: string; lease: Lease} | null>(null);
  const [start, setStart] = useState(demoDate);
  const latest = (unit: string) => w.leases.filter(l => l.unit === unit).every(l => l.end && l.end < start);
  const options = w.units.filter(u => !u.maintenance && latest(u.id));
  const [selected, setSelected] = useState(action.id ?? options[0]?.id ?? "");
  const [rent, setRent] = useState<string | null>(null);
  const unit = options.find(u => u.id === selected);
  const property = w.properties.find(p => p.id === unit?.property);

  if (createdInvite) return <InvitationReady url={createdInvite.url} lease={createdInvite.lease} close={close} />;

  return <Form title="Assign tenant" description="Link a tenant to a unit and set the agreed rent." close={close} label="Create lease & invitation" submit={data => {
    const tenant = text(data, "tenant"), email = text(data, "email"), amount = value(data, "rent"), end = text(data, "end");
    if (!unit || !tenant || !email || !Number.isInteger(amount) || amount <= 0) return "Choose an available unit and enter valid tenant and rent details.";
    if (!start || (end && end < start)) return "The end date must fall on or after the start date.";
    try { assertProperty(w, unit.property); } catch(e) { return e instanceof Error ? e.message : "Verification required."; }
    const lease: Lease = { id: uid("RF"), unit: unit.id, tenant, email, rent: amount, start, end: end || undefined };
    const firstRent = data.has("bill") ? newRent(w, lease, dateMonth(start), data.has("prorate")) : undefined;
    let url: string;
    try { url = createDemoInvitation(w, lease); } catch(e) { return e instanceof Error ? e.message : "Could not prepare invitation."; }
    change(current => ({ ...current, leases: [...current.leases, lease], charges: firstRent ? [...current.charges, firstRent] : current.charges }), `Assigned ${tenant} to Unit ${unit.name}.`);
    setCreatedInvite({url,lease});
  }}>
    <div className="splitFields"><Field label="Lease start"><input type="date" name="start" required value={start} onChange={e => { if (e.target.value) { setStart(e.target.value); setRent(null); } }} /></Field><Field label="Lease end (optional)"><input type="date" name="end" min={start} /></Field></div>
    <Field label="Available unit"><Select required value={unit?.id ?? ""} onChange={e => { setSelected(e.target.value); setRent(null); }}><option value="" disabled>Select a unit</option>{options.map(u => <option key={u.id} value={u.id}>{w.properties.find(p => p.id === u.property)?.name} · {u.name} · {u.type}</option>)}</Select></Field>
    {unit && <div className="chosenUnit"><KeyRound size={16} /><span>{property?.name} · {unit.type}</span><b>{money(unit.rent)} asking rent</b></div>}
    {!options.length && <p className="formHint">There are no available units for this date. <button type="button" className="textButton" onClick={() => open({ kind: "unit" })}>Add a unit</button></p>}
    <Field label="Tenant’s full name"><input name="tenant" required placeholder="e.g. Alex Mwangi" /></Field>
    <Field label="Email"><input type="email" name="email" required placeholder="tenant@example.test" /></Field>
    <Field label="Agreed monthly rent (KES)"><input name="rent" type="number" min={1} required value={rent ?? unit?.rent ?? ""} onChange={e => setRent(e.target.value)} /></Field>
    <label className="check"><input type="checkbox" name="bill" defaultChecked /> Generate first rent charge</label><label className="check"><input type="checkbox" name="prorate" defaultChecked /> Prorate rent for the occupied days in that month</label>
  </Form>;
}

function InvitationReady({url,lease,close}:{url:string;lease:Lease;close:()=>void}) {
  const [copyStatus,setCopyStatus] = useState("");
  return <Modal title="Tenant invitation ready" description="Preview the tenant’s quick signup." onClose={close}><div className="inviteReady"><div className="chosenUnit"><KeyRound size={19}/><span>{lease.tenant}</span><b>{money(lease.rent)} / month</b></div><p>The invitation is prepared for <strong>{lease.email}</strong>. Their assigned unit and rent are already included.</p><a className="btn primary" href={url}>Open tenant invitation</a><button className="btn secondary" onClick={() => navigator.clipboard.writeText(url).then(() => setCopyStatus("Demo invitation link copied.")).catch(() => setCopyStatus("Couldn’t copy the link. Open the invitation and copy its address."))}><Link2 size={16}/> Copy invitation link</button><p className="formHint">No email is sent in this preview. Newly created invitations and leases work in this browser; the sample invitation in the screen library can be opened independently.</p><p role="status" className="formHint">{copyStatus}</p></div></Modal>;
}

function Pay({ w, charge, context, change, close, open }: DialogProps & { charge: Charge }) {
  const [amount, setAmount] = useState("");
  const [outcome, setOutcome] = useState<PaymentState>("Confirmed");
  const [stage, setStage] = useState<"amount" | "review" | "waiting">("amount");
  const [payer, setPayer] = useState("");
  const rest = balance(w, charge);
  const { lease, unit, property } = unitFor(w, charge.lease);
  const guest = context === "guest";
  useVerifications();
  let ready = false;
  try { ready = !!unit && eligible(w, unit.property, true); } catch {}
  if (!ready) return <Modal title="Collections paused" description="Property approval or payout setup needs attention." onClose={close}><p className="applicationNote">Your rent receipts and payment history remain available. This platform block must not lower your rent score. Contact the landlord for support.</p></Modal>;
  function finish() {
    if (!lease) return;
    try { assertProperty(w, unit?.property || "", true); } catch { setStage("amount"); return; }
    const payment: Payment = { id: uid("RF-P"), lease: lease.id, amount: Number(amount), payer: guest ? payer : lease.tenant, date: demoDate, method: w.settings.method, state: outcome, settled: false, target: charge.id, allocations: [] };
    const record = outcome === "Confirmed" ? allocate(w, payment, lease.id, charge.id) : payment;
    change(current => ({ ...current, payments: [record, ...current.payments] }), outcome === "Confirmed" ? `${money(Number(amount))} demo payment confirmed.` : `Demo payment recorded as ${outcome.toLowerCase()}.`);
    if (guest) close(); else open({ kind: "payment", id: record.id });
  }
  if (stage === "waiting") return <Modal title="Waiting for confirmation" description="Demo payment · No money moves" onClose={close}>
    <div className="checkoutWaiting"><span className="waitingPhone"><Smartphone size={31}/></span><h3>Approve your rent payment</h3><p>In the live pilot, you’ll approve the M-Pesa prompt on your phone. This preview does not send a prompt.</p><strong>{money(Number(amount))}</strong><span>{property?.name} · Unit {unit?.name}</span><div className="pendingCallout">Your balance changes only after payment is verified.</div></div>
    <div className="demoControl"><small>PREVIEW CONTROL</small><button className="btn primary" onClick={finish}>{outcome === "Confirmed" ? "Complete simulated payment" : `Simulate ${outcome.toLowerCase()} result`}</button></div>
  </Modal>;
  if (stage === "review") return <Modal title="Review your payment" description="A smaller payment. A step closer to paid." onClose={close}>
    <div className="checkoutUnit"><Building2 size={21}/><div><strong>{property?.name}</strong><span>Unit {unit?.name} · {lease?.tenant}</span></div><Badge value={paid(w,charge.id)>0 ? "Part paid" : "Unpaid"}/></div>
    <dl className="checkoutBreakdown"><dt>Monthly rent</dt><dd>{money(charge.amount)}</dd><dt>Already paid</dt><dd>{money(paid(w,charge.id))}</dd><dt>This payment</dt><dd>{money(Number(amount))}</dd></dl>
    <div className="checkoutRemaining"><span>Balance after confirmation</span><strong>{money(Math.max(0,rest-Number(amount)))}</strong></div>
    <div className="checkoutProvider"><Smartphone size={21}/><div><strong>{w.settings.method}</strong><span>Planned provider: Paystack · Kenya / KES</span></div><span className="flatTag">Demo</span></div>
    <p className="formHint">Review this amount before continuing. No fee is charged or calculated in this preview.</p>
    <div className="modalButtons"><button className="btn secondary" onClick={() => setStage("amount")}>Change amount</button><button className="btn primary" onClick={() => setStage("waiting")}>Continue to demo checkout</button></div>
  </Modal>;
  return <Form title={guest ? "Contribute a portion" : "Pay rent, at your pace."} description="Choose a portion that works for you. Demo payment only." close={close} label="Review payment" submit={() => {
    const part = Number(amount);
    if (!lease || !Number.isInteger(part) || part <= 0 || part > rest) return "Enter a whole amount between KES 1 and the remaining balance.";
    if (guest && !payer.trim()) return "Enter the payer name.";
    setStage("review");
  }}>
    <div className="checkoutUnit"><Building2 size={21}/><div><strong>{property?.name} · {unit?.name}</strong><span>{dateLabel(charge.month,{month:"long",year:"numeric"})} rent</span></div></div>
    <div className="checkoutBalance"><span>Remaining rent</span><strong>{money(rest)}</strong><small>of {money(charge.amount)} · Due {dateLabel(dueDate(w,charge))}</small></div>
    {guest && <Field label="Payer name"><input required value={payer} onChange={e => setPayer(e.target.value)} placeholder="Name for the demo receipt" /></Field>}
    <Field label="How much would you like to pay? (KES)" hint="Every confirmed portion reduces your rent balance."><input name="amount" type="number" autoFocus required min={1} max={rest} placeholder="Enter your amount" value={amount} onChange={e => setAmount(e.target.value)} /></Field>
    <div className="amountShortcuts">{[5000,10000].filter(n => n < rest).map(n => <button type="button" className={Number(amount)===n ? "chosen":""} key={n} onClick={() => setAmount(String(n))}>{money(n)}</button>)}<button type="button" className={Number(amount)===rest ? "chosen":""} onClick={() => setAmount(String(rest))}>Full balance</button></div>
    {Number(amount)>0 && Number(amount)<=rest && <div className="checkoutPreview"><span>Balance after this portion</span><b>{money(rest-Number(amount))}</b></div>}
    {!guest && <details className="scenarioControls"><summary>Preview other payment outcomes</summary><Field label="Simulated result"><Select value={outcome} onChange={e => setOutcome(e.target.value as PaymentState)}><option>Confirmed</option><option>Pending</option><option>Failed</option></Select></Field></details>}
  </Form>;
}

function PaymentDetail({ w, payment: p, close, context, change, open }: DialogProps & { payment: Payment }) {
  const [leaseId, setLeaseId] = useState(p.lease ?? "");
  const [chargeId, setChargeId] = useState(p.target ?? "");
  const [confirmReversal, setConfirmReversal] = useState(false);
  const admin = context === "landlord";
  const openCharges = w.charges.filter(c => c.lease === leaseId && (balance(w, c) > 0 || c.id === p.target));
  function save(next: Payment, message: string) {
    change(current => ({ ...current, payments: current.payments.map(payment => payment.id === next.id ? next : payment) }), message);
  }
  function confirm(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!leaseId) return;
    const next = allocate(w, { ...p, state: "Confirmed", target: chargeId || undefined, date: p.state === "Pending" ? demoDate : p.date }, leaseId, chargeId || undefined);
    save(next, p.state === "Pending" ? "Pending demo payment confirmed." : "Demo payment matched to the lease.");
  }
  return <Modal title={p.state === "Confirmed" ? "Payment confirmed" : p.state === "Pending" ? "Payment is pending" : p.state === "Failed" ? "Payment unsuccessful" : "Payment details"} description="Demo transaction · No money moved" onClose={close}>
    {p.state === "Confirmed" && <div className="receiptSuccess"><CheckCheck size={22}/><span>Your portion has been added to your rent.</span></div>}
    {(p.state === "Pending" || p.state === "Failed") && <div className="pendingCallout">{p.state === "Pending" ? "Your balance is unchanged while confirmation is pending." : "Your balance is unchanged. You can try again."}</div>}
    <PaymentSummary w={w} p={p} />
    {p.state === "Confirmed" && p.lease && <div className="checkoutRemaining"><span>Remaining monthly rent</span><strong>{money(w.charges.filter(c => c.lease===p.lease && c.month===demoMonth && c.type==="Rent").reduce((sum,c)=>sum+balance(w,c),0))}</strong></div>}
    {p.state === "Failed" && p.target && <div className="modalButtons"><button className="btn primary" onClick={() => open({kind:"pay",id:p.target})}>Try again</button></div>}
    {admin && (p.state === "Pending" || (p.state === "Confirmed" && !p.lease)) && <form className="modalForm reconciliationForm" onSubmit={confirm}>
      <Field label="Match to a lease"><Select required value={leaseId} onChange={e => { setLeaseId(e.target.value); setChargeId(""); }}><option value="" disabled>Select lease</option>{w.leases.map(l => <option key={l.id} value={l.id}>{l.tenant} · {unitFor(w, l.id).unit?.name}</option>)}</Select></Field>
      <Field label="Allocate to"><Select value={chargeId} onChange={e => setChargeId(e.target.value)}><option value="">Oldest open charges</option>{openCharges.map(c => <option key={c.id} value={c.id}>{c.month} · {c.type} · {money(balance(w, c))}</option>)}</Select></Field>
      <div className="modalButtons">{p.state === "Pending" && <button type="button" className="btn secondary" onClick={() => save({ ...p, state: "Failed" }, "Demo payment marked as failed.")}>Mark failed</button>}<button className="btn primary">{p.state === "Pending" ? "Confirm & allocate" : "Match payment"}</button></div>
    </form>}
    {p.state === "Confirmed" && (p.lease || admin) && <div className="modalButtons paymentActions">
      {admin && p.lease && <button className={`btn ${confirmReversal ? "danger" : "secondary"}`} onClick={() => {
        if (!confirmReversal) return setConfirmReversal(true);
        save({ ...p, state: "Reversed" }, "Payment reversed. Affected balances were recalculated.");
      }}>{confirmReversal ? "Confirm reversal" : "Reverse payment"}</button>}
      {admin && !p.settled && <button className="btn secondary" onClick={() => save({ ...p, settled: true }, "Demo payment marked as settled.")}>Mark settled</button>}
      {p.lease && <button className="btn primary" onClick={() => receipt(w, p)}><Download size={16} /> Download receipt</button>}
    </div>}
  </Modal>;
}

function LeaseDetail({ w, lease: l, close, open, change }: DialogProps & { lease: Lease }) {
  const [inviteUrl, setInviteUrl] = useState<string | null>(null);
  const [inviteError, setInviteError] = useState("");
  const { unit, property } = unitFor(w, l.id);
  const [edit, setEdit] = useState<"end" | "move" | "renew" | null>(null);
  const invoices = w.charges.filter(c => c.lease === l.id).sort((a, b) => b.month.localeCompare(a.month));
  const currentRent = invoices.find(c => c.month === demoMonth && c.type === "Rent");
  const credit = leaseCredit(w, l.id);
  const ended = !!l.end && l.end < demoDate;
  const optionUnits = w.units.filter(u => u.id !== l.unit && !u.maintenance && w.leases.filter(lease => lease.unit === u.id).every(lease => lease.end && lease.end < demoDate));
  if (inviteUrl) return <InvitationReady url={inviteUrl} lease={l} close={() => setInviteUrl(null)} />;
  if (edit) return <Form title={edit === "move" ? "Move tenant" : edit === "renew" ? "Update lease terms" : "End lease"} description={edit === "move" ? "The old lease and its payment history are kept. The new unit gets a new lease and reference." : edit === "renew" ? "Changes apply to rent bills generated after this update." : "Existing rent and payment records remain available."} close={() => setEdit(null)} label={edit === "move" ? "Move tenant" : edit === "renew" ? "Save terms" : "End lease"} submit={data => {
    const end = text(data, "end");
    if ((edit === "end" && (!end || end < l.start)) || (end && end < demoDate && edit === "renew")) return "Choose a valid end date.";
    if (edit === "renew") {
      const rent = value(data, "rent");
      if (!Number.isInteger(rent) || rent <= 0) return "Enter a valid rent amount.";
      change(current => ({ ...current, leases: current.leases.map(old => old.id === l.id ? { ...old, rent, end: end || undefined } : old) }), `Updated lease terms for ${l.tenant}.`);
    } else if (edit === "end") {
      change(current => ({ ...current, leases: current.leases.map(old => old.id === l.id ? { ...old, end } : old) }), `Ended the lease for ${l.tenant} on ${dateLabel(end)}.`);
    } else {
      const nextUnit = optionUnits.find(u => u.id === text(data, "unit"));
      if (!nextUnit || l.start >= demoDate) return "Choose an available destination unit for this move.";
      try { assertProperty(w, nextUnit.property); } catch(e) { return e instanceof Error ? e.message : "Verification required."; }
      const next = { ...l, id: uid("RF"), unit: nextUnit.id, start: demoDate, end: undefined, plan: undefined, rent: nextUnit.rent };
      const invoice = newRent(w, next, demoMonth, true);
      change(current => ({ ...current, leases: [...current.leases.map(old => old.id === l.id ? { ...old, end: "2026-12-07" } : old), next], charges: [...current.charges, invoice] }), `Moved ${l.tenant} to Unit ${nextUnit.name}.`);
    }
    setEdit(null);
  }}>
    {edit === "move" ? <Field label="Destination unit"><Select name="unit" required defaultValue=""><option value="" disabled>Choose a unit</option>{optionUnits.map(u => <option key={u.id} value={u.id}>{w.properties.find(p => p.id === u.property)?.name} · {u.name}</option>)}</Select></Field> : <Field label={edit === "renew" ? "New end date (optional)" : "End date"}><input type="date" name="end" defaultValue={edit === "end" ? demoDate : l.end} min={edit === "end" ? l.start : demoDate} required={edit === "end"} /></Field>}
    {edit === "renew" && <Field label="Monthly rent for future bills (KES)"><input type="number" min={1} name="rent" required defaultValue={l.rent} /></Field>}
  </Form>;
  return <Modal title={l.tenant} description={`${property?.name} · Unit ${unit?.name} · ${l.id}`} onClose={close}>
    <div className="paymentSummary"><dl><dt>Monthly rent</dt><dd>{money(l.rent)}</dd><dt>Start date</dt><dd>{dateLabel(l.start)}</dd><dt>End date</dt><dd>{l.end ? dateLabel(l.end) : "Ongoing"}</dd><dt>Available credit</dt><dd>{money(credit)}</dd><dt>Open balance</dt><dd>{money(invoices.reduce((total, c) => total + balance(w, c), 0))}</dd></dl></div>
    <div className="leaseActions">
      {!ended && <button className="btn primary" onClick={() => { try { setInviteUrl(createDemoInvitation(w,l)); } catch(e) { setInviteError(e instanceof Error ? e.message : "Could not create invitation."); } }}>Prepare tenant invitation</button>}
      <button className="btn secondary" onClick={() => open({ kind: "charge", id: l.id })}>Add charge</button>
      {currentRent && !ended && <button className="btn secondary" onClick={() => open({ kind: "plan", id: l.id })}>{l.plan ? "Edit installment plan" : "Set installment plan"}</button>}
      <button className="btn secondary" onClick={() => copyPayLink(w, l).then(() => change(current => current, "Demo payment link copied.", false)).catch(() => change(current => current, "Couldn’t copy the payment link.", false))}><Link2 size={16} /> Copy payment link</button>
      {!ended && <><button className="btn secondary" onClick={() => setEdit("renew")}>Update terms</button><button className="btn secondary" disabled={!optionUnits.length || l.start >= demoDate} onClick={() => setEdit("move")}><ArrowLeftRight size={16} /> Move tenant</button><button className="btn secondary" onClick={() => setEdit("end")}>End lease</button></>}
    </div>
    {inviteError && <p className="formError" role="alert">{inviteError}</p>}
    <ul className="leaseInvoices">{invoices.map(c => <li key={c.id}><div><b>{dateLabel(c.month, { month: "short", year: "numeric" })} · {c.type}</b><small>Due {dateLabel(dueDate(w, c))}</small></div><strong>{money(balance(w, c))} due</strong>{credit > 0 && balance(w, c) > 0 && <button className="textButton" onClick={() => change(current => ({ ...current, payments: applyCredit(current, c) }), "Applied available credit to the charge.")}>Apply credit</button>}</li>)}</ul>
  </Modal>;
}

function Plan({ w, lease, charge, close, change }: DialogProps & { lease: Lease; charge: Charge }) {
  const [parts, setParts] = useState(lease.plan?.items.length ?? 2);
  return <Form title="Agreed installments" description={`${lease.tenant} · ${money(charge.amount)} December rent · ${money(paid(w, charge.id))} paid`} close={close} label="Save installment plan" submit={data => {
    const items = Array.from({ length: parts }, (_, i) => ({ due: text(data, "due" + i), amount: value(data, "amount" + i) })).sort((a, b) => a.due.localeCompare(b.due));
    if (items.some(i => !i.due || !Number.isInteger(i.amount) || i.amount <= 0) || new Set(items.map(i => i.due)).size !== items.length) return "Enter a positive amount and a different due date for each installment.";
    if (items.reduce((sum, i) => sum + i.amount, 0) !== charge.amount) return `Installments must add up to ${money(charge.amount)}.`;
    change(current => ({ ...current, leases: current.leases.map(l => l.id === lease.id ? { ...l, plan: { month: demoMonth, items } } : l) }), "Installment plan saved.");
    close();
  }}>
    <Field label="Number of installments"><Select value={parts} onChange={e => setParts(Number(e.target.value))}><option value={2}>2 installments</option><option value={3}>3 installments</option></Select></Field>
    {Array.from({ length: parts }, (_, i) => <div className="splitFields" key={i}><Field label={`Installment ${i + 1} amount`}><input name={`amount${i}`} type="number" min={1} required defaultValue={lease.plan?.items[i]?.amount} /></Field><Field label="Due date"><input name={`due${i}`} type="date" required defaultValue={lease.plan?.items[i]?.due ?? ["2026-12-05", "2026-12-15", "2026-12-25"][i]} /></Field></div>)}
  </Form>;
}

function SearchDialog({ w, close, open, go }: Pick<DialogProps, "w" | "close" | "open" | "go">) {
  const [query, setQuery] = useState("");
  const phrase = query.trim().toLowerCase();
  const pages = [{ name: "Collections overview", path: "overview" }, { name: "Properties", path: "properties" }, { name: "Units", path: "units" }, { name: "Residents & leases", path: "residents" }, { name: "Rent ledger", path: "invoices" }, { name: "Payments", path: "payments" }, { name: "Reconciliation", path: "reconciliation" }, { name: "Reminders", path: "reminders" }, { name: "Reports", path: "reports" }, { name: "Workspace settings", path: "settings" }].filter(p => p.name.toLowerCase().includes(phrase));
  const leases = phrase ? w.leases.filter(l => `${l.tenant} ${l.id} ${unitFor(w, l.id).unit?.name}`.toLowerCase().includes(phrase)).slice(0, 5) : [];
  const payments = phrase ? w.payments.filter(p => p.id.toLowerCase().includes(phrase)).slice(0, 5) : [];
  return <Modal title="Search workspace" onClose={close}><label className="filter searchDialogField"><Search size={17} /><input aria-label="Search workspace" autoFocus placeholder="Search pages, residents, units, or payment references" value={query} onChange={e => setQuery(e.target.value)} /></label>
    <div className="searchResults">{pages.map(p => <button key={p.path} onClick={() => { go(p.path); close(); }}><Building2 size={16} />{p.name}</button>)}{leases.map(l => <button key={l.id} onClick={() => open({ kind: "lease", id: l.id })}><KeyRound size={16} />{l.tenant} · {unitFor(w, l.id).unit?.name}</button>)}{payments.map(p => <button key={p.id} onClick={() => open({ kind: "payment", id: p.id })}><ReceiptText size={16} />{p.id} · {money(p.amount)}</button>)}{!pages.length && !leases.length && !payments.length && <Empty title="No matches" />}</div>
  </Modal>;
}
