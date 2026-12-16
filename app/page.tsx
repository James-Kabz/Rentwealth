"use client";

import { useEffect, useRef, useState } from "react";
import { ArrowLeftRight, Bell, Building2, ChevronDown, ChevronsUpDown, FlaskConical, House, LayoutDashboard, Menu, PanelLeftClose, PanelLeftOpen, Search, Settings2, Wallet, X, type LucideIcon } from "lucide-react";
import { dateLabel, demoDate, demoMonth, seed, type Workspace } from "./data";
import { DemoDialog } from "./dialogs";
import { Overview } from "./overview";
import { LoanApplicationsScreen, RentScoreScreen } from "./credit-screens";
import { TenantScreen, WorkspaceScreen, type Action, type Update } from "./screens";
import { Avatar, Empty, Select } from "./ui";
import { activeWorkspaceKey, emptyWorkspace, workspaceOwnersKey, workspaceStorageKey } from "./onboarding";
import { activeTenantKey, resolveDemoInvitation } from "./tenant-invites";

const storageKey = workspaceStorageKey;
const groups: { label: string; icon: LucideIcon; items: [string, string][] }[] = [
  { label: "Portfolio", icon: Building2, items: [["properties", "Properties"], ["units", "Units"], ["residents", "Residents & leases"]] },
  { label: "Collections", icon: Wallet, items: [["invoices", "Rent ledger"], ["payments", "Payments"], ["reconciliation", "Reconciliation"], ["reminders", "Reminders"]] },
  { label: "Workspace", icon: Settings2, items: [["reports", "Reports"], ["settings", "Settings"]] },
];
const names = Object.fromEntries([["overview", "Overview"], ...groups.flatMap(g => g.items), ["rent", "My rent"], ["history", "Payment history"], ["score", "My rent score"], ["loans", "Loan applications"], ["lender-review", "Application review"]]);

export default function RentWealth() {
  const [workspaces, setWorkspaces] = useState<Workspace[]>(seed);
  const [ready, setReady] = useState(false);
  const [workspaceId, setWorkspaceId] = useState("urban");
  const [workspaceOwners, setWorkspaceOwners] = useState<Record<string, string>>({});
  const [role, setRole] = useState<"landlord" | "tenant" | "lender">("landlord");
  const [guestRef, setGuestRef] = useState<{ workspace: string; lease: string } | null>(null);
  const [section, setSection] = useState("overview");
  const [tenantId, setTenantId] = useState("");
  const [portalToken, setPortalToken] = useState<string | null>(null);
  const [portalError, setPortalError] = useState("");
  const [month, setMonth] = useState(demoMonth);
  const [action, setAction] = useState<Action | null>(null);
  const [toast, setToast] = useState("");
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [expanded, setExpanded] = useState({ Portfolio: true, Collections: true, Workspace: true } as Record<string, boolean>);
  const main = useRef<HTMLElement>(null);
  const toggle = useRef<HTMLButtonElement>(null);
  const mobileNavigation = useRef<HTMLDivElement>(null);
  const closeNav = useRef<HTMLButtonElement>(null);
  const messageTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => {
    const params = new URLSearchParams(location.search);
    const screen = params.has("portal") ? null : params.get("screen");
    let loaded = seed();
    let activeId: string | null = null;
    let savedTenant: string | null = null;
    try {
      const saved = localStorage.getItem(storageKey);
      if (saved) {
        const parsed = JSON.parse(saved);
        if (Array.isArray(parsed) && parsed.length && parsed.every(w => Array.isArray(w.units) && Array.isArray(w.payments))) loaded = parsed;
      }
      activeId = localStorage.getItem(activeWorkspaceKey);
      savedTenant = localStorage.getItem(activeTenantKey);
      const owners = JSON.parse(localStorage.getItem(workspaceOwnersKey) || "{}");
      if (owners && typeof owners === "object" && !Array.isArray(owners)) setWorkspaceOwners(owners);
    } catch { /* Seed data is available when browser storage is disabled. */ }
    if (screen === "welcome") {
      if (!loaded.some(w => w.id === "welcome-preview")) loaded = [...loaded, emptyWorkspace("Lilian", "welcome-preview")];
      setWorkspaceId("welcome-preview");
    } else {
      const requested = params.get("workspace") || (!screen ? activeId : null);
      if (requested && loaded.some(w => w.id === requested)) setWorkspaceId(requested);
    }
    setWorkspaces(loaded);
    const requestedPortal = params.has("portal") ? params.get("portal") || "" : !screen && !params.has("workspace") ? savedTenant : null;
    if (requestedPortal !== null) {
      try {
        const result = resolveDemoInvitation(requestedPortal, loaded);
        if (!result.ok) setPortalError(result.message);
        else if (result.invite.status !== "accepted" || savedTenant !== requestedPortal) setPortalError("Open and accept your landlord’s invitation to access your home.");
        else {
          setPortalToken(requestedPortal);
          setWorkspaceId(result.workspace.id);
          setTenantId(result.lease.id);
          setRole("tenant");
          setSection("rent");
        }
      } catch { setPortalError("This tenant preview is unavailable. Open your invitation again."); }
    }
    const readLink = () => {
      const ref = requestedPortal !== null ? null : new URLSearchParams(location.hash.slice(1)).get("pay");
      if (ref) {
        const [workspace, lease] = ref.split(".");
        setGuestRef({ workspace, lease });
      } else setGuestRef(null);
      setAction(null);
    };
    readLink();
    const landlordScreens = ["overview", "properties", "units", "residents", "invoices", "payments", "reconciliation", "reminders", "reports", "settings"];
    if (screen && landlordScreens.includes(screen)) setSection(screen);
    if (screen && ["tenant", "pay", "receipt", "history", "score", "loans"].includes(screen)) {
      setRole("tenant");
      setSection(["history","score","loans"].includes(screen) ? screen : "rent");
      if (screen === "pay") setAction({kind:"pay", id:"INV-61"});
      if (screen === "receipt") setAction({kind:"payment", id:"RF-P61A"});
    }
    if (screen === "lender-review") {setRole("lender");setSection("lender-review");}
    if (screen === "assign") {setSection("residents");setAction({kind:"assign"});}
    if (screen === "setup-property") {setSection("properties");setAction({kind:"property"});}
    if (screen === "setup-units") {setSection("units");setAction({kind:"unit"});}
    if (screen === "setup-tenant") {setSection("residents");setAction({kind:"assign"});}
    window.addEventListener("hashchange", readLink);
    function syncDemo(event: StorageEvent) {
      if (event.key !== storageKey || !event.newValue) return;
      try {
        const saved = JSON.parse(event.newValue);
        if (Array.isArray(saved) && saved.length) setWorkspaces(saved);
      } catch { /* Ignore data outside this demo. */ }
    }
    window.addEventListener("storage", syncDemo);
    setReady(true);
    return () => {
      window.removeEventListener("hashchange", readLink);
      window.removeEventListener("storage", syncDemo);
    };
  }, []);

  useEffect(() => {
    if (!ready) return;
    try { localStorage.setItem(storageKey, JSON.stringify(workspaces)); } catch { /* The current session can still be demonstrated. */ }
  }, [ready, workspaces]);

  useEffect(() => {
    function shortcut(event: KeyboardEvent) {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k" && role === "landlord" && !guestRef) {
        event.preventDefault();
        setAction({ kind: "search" });
      }
      if (event.key === "Escape" && mobileOpen) {
        setMobileOpen(false);
        toggle.current?.focus();
      }
      if (event.key === "Tab" && mobileOpen) {
        const items = mobileNavigation.current?.querySelectorAll<HTMLElement>("button:not(:disabled), select:not(:disabled)");
        if (items?.length) {
          const first = items[0], last = items[items.length - 1];
          if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last.focus(); }
          if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first.focus(); }
        }
      }
    }
    window.addEventListener("keydown", shortcut);
    return () => window.removeEventListener("keydown", shortcut);
  }, [role, guestRef, mobileOpen]);

  useEffect(() => {
    if (mobileOpen) closeNav.current?.focus();
  }, [mobileOpen]);

  const w = workspaces.find(ws => ws.id === (guestRef?.workspace ?? workspaceId)) ?? workspaces[0];
  const landlordName = workspaceOwners[w.id] || "Lilian Wambui";
  const tenant = w.leases.find(l => l.id === (guestRef?.lease ?? tenantId)) ?? (guestRef || portalToken ? undefined : w.leases[0]);
  const visibleSection = section.split(":")[0];
  const activeWorkspace = Boolean(!guestRef || w.id === guestRef.workspace);

  function notify(message: string) {
    setToast(message);
    if (messageTimer.current) clearTimeout(messageTimer.current);
    messageTimer.current = setTimeout(() => setToast(""), 4200);
  }

  const change: Update = (fn, message, log = true) => {
    if (log) setWorkspaces(all => all.map(item => {
      if (item.id !== w.id) return item;
      const next = fn(item);
      return { ...next, activity: [message, ...next.activity].slice(0, 70) };
    }));
    notify(message);
  };

  function go(page: string) {
    setSection(page);
    setMobileOpen(false);
    const group = groups.find(g => g.items.some(([id]) => id === page.split(":")[0]));
    if (group) setExpanded(state => ({ ...state, [group.label]: true }));
    window.scrollTo(0, 0);
    requestAnimationFrame(() => main.current?.focus({ preventScroll: true }));
  }

  function switchRole() {
    const next = role === "tenant" ? "landlord" : "tenant";
    setRole(next);
    setAction(null);
    go(next === "tenant" ? "rent" : "overview");
  }

  function switchWorkspace(id: string) {
    setWorkspaceId(id);
    setTenantId("");
    setMonth(demoMonth);
    setAction(null);
    go(role === "landlord" ? "overview" : role === "lender" ? "lender-review" : "rent");
  }

  const navButton = (page: string, label: string, Icon?: LucideIcon) => <button key={page} className={`navItem ${visibleSection === page ? "selected" : ""} ${Icon ? "topNav" : "nestedNav"}`} title={label} aria-current={visibleSection === page ? "page" : undefined} onClick={() => go(page)}>{Icon && <Icon size={18} strokeWidth={1.75} />}<span>{label}</span></button>;

  function reset() {
    setWorkspaces(seed());
    setRole("landlord");
    switchWorkspace("urban");
    notify("Sample workspaces restored.");
  }

  const brand = <><span className="brandMark" aria-hidden="true"><House size={21} strokeWidth={2} /><i /></span><span>RentWealth<span className="brandDot">.</span></span></>;

  if (!ready) return <main className="portalLoading" role="status"><span className="brand">{brand}</span><p>Opening your workspace…</p></main>;
  if (portalError) return <main className="inviteUnavailable card"><h1>Your invitation needs attention.</h1><p>{portalError}</p><a className="btn secondary" href="/screens/">Back to RentWealth</a></main>;

  return <div className={`appShell ${collapsed ? "navCollapsed" : ""} ${guestRef ? "guestShell" : ""} ${mobileOpen ? "mobileOpen" : ""}`}>
    <a href="#main" className="skip" onClick={event => { event.preventDefault(); main.current?.focus(); }}>Skip to main content</a>
    {!guestRef && <>
      <button className="scrim" type="button" tabIndex={-1} aria-label="Close navigation" onClick={() => { setMobileOpen(false); toggle.current?.focus(); }} />
      <aside className="sidebar"><div className="sidebarInner" ref={mobileNavigation}>
        <div className="brandRow"><button className="brand" onClick={() => go(role === "landlord" ? "overview" : role === "lender" ? "lender-review" : "rent")} aria-label="RentWealth home">{brand}</button><button className="iconBtn mobileClose" ref={closeNav} onClick={() => { setMobileOpen(false); toggle.current?.focus(); }} aria-label="Close navigation"><X size={20} /></button></div>
        <div className="workspacePicker"><Avatar name={role === "lender" ? "Pilot lender" : w.name} box /><div><strong>{role === "lender" ? "Pilot lender" : w.name}</strong><span>{role === "landlord" ? "Landlord workspace" : role === "lender" ? "Sandbox lender" : "Tenant portal"}</span></div>{!portalToken && role !== "lender" && <><ChevronsUpDown size={15} className="pickerIcon" /><select aria-label="Switch workspace" value={w.id} onChange={e => switchWorkspace(e.target.value)}>{workspaces.map(ws => <option value={ws.id} key={ws.id}>{ws.name}</option>)}</select></>}</div>
        <nav aria-label="Main navigation">
          {role === "landlord" ? <>
            <div className="navCaption">WORKSPACE</div>
            {navButton("overview", "Overview", LayoutDashboard)}
            {groups.map(({ label, icon: Icon, items }) => <div key={label} className="navGroup">
              <button type="button" className="navGroupButton" title={label} aria-expanded={expanded[label] && (!collapsed || mobileOpen)} aria-controls={"nav-" + label.toLowerCase()} onClick={() => {
                if (collapsed && !mobileOpen) { setCollapsed(false); setExpanded(state => ({ ...state, [label]: true })); }
                else setExpanded(state => ({ ...state, [label]: !state[label] }));
              }}><Icon size={18} strokeWidth={1.75} /><span>{label}</span><ChevronDown className={expanded[label] ? "" : "chevronClosed"} size={16} /></button>
              <div id={"nav-" + label.toLowerCase()} className="nested" hidden={!expanded[label]}>{items.map(([page, name]) => navButton(page, name))}</div>
            </div>)}
          </> : role === "lender" ? <><div className="navCaption">LENDER PREVIEW</div>{navButton("lender-review","Applications",Wallet)}</> : <><div className="navCaption">TENANT PORTAL</div>{navButton("rent", "My rent", House)}{navButton("history", "Payment history", Wallet)}{navButton("score","My rent score",LayoutDashboard)}{navButton("loans","Loan applications",Wallet)}</>}
        </nav>
        <div className="sidebarBottom">
          <button className="navGroupButton collapseButton" title={collapsed ? "Expand sidebar" : "Collapse sidebar"} aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"} onClick={() => setCollapsed(value => !value)}>{collapsed ? <PanelLeftOpen size={18} /> : <PanelLeftClose size={18} />}<span>Collapse sidebar</span></button>
          <div className="sidebarProfile"><Avatar name={role === "landlord" ? landlordName : role === "lender" ? "Demo reviewer" : tenant?.tenant ?? "Tenant"} index={3} /><div><b>{role === "landlord" ? landlordName : role === "lender" ? "Demo reviewer" : tenant?.tenant ?? "Tenant"}</b><small>{role === "landlord" ? "Demo administrator" : role === "lender" ? "Sandbox lender" : "Demo resident"}</small></div></div>
        </div>
      </div></aside>
    </>}
    <div className="workspaceMain">
      <header className="toolbar">
        {guestRef ? <div className="brand guestBrand">{brand}</div> : <div className="breadcrumbs"><button className="iconBtn mobileToggle" ref={toggle} aria-label="Open navigation" aria-expanded={mobileOpen} onClick={() => setMobileOpen(true)}><Menu size={22} /></button><span>{role === "lender" ? "Pilot lender" : w.name}</span><i>/</i><b>{names[visibleSection] ?? "Overview"}</b></div>}
        <div className="toolbarActions">
          {!guestRef && <a className="pilotLink" href="/screens/">Pilot screens</a>}
          {!guestRef && role === "landlord" && <button className="searchTrigger" aria-label="Search workspace" onClick={() => setAction({ kind: "search" })}><Search size={16} /><span>Search workspace</span><kbd>⌘ K</kbd></button>}
          {!guestRef && !portalToken && role === "tenant" && <Select aria-label="Demo tenant" value={tenant?.id ?? ""} onChange={e => { setTenantId(e.target.value); go(["score","loans","history"].includes(section) ? section : "rent"); }}>{w.leases.map(l => <option key={l.id} value={l.id}>{l.tenant}</option>)}</Select>}
          <span className="demoBadge" title={`Sample data as of ${dateLabel(demoDate)}. Payments are simulated.`}><FlaskConical size={14} /> Demo mode</span>
          {!guestRef && !portalToken && <>{role !== "lender" && <button className="iconBtn reminderIcon" title={role === "landlord" ? "Reminders" : "Payment history"} aria-label={role === "landlord" ? "Reminders" : "Payment history"} onClick={() => go(role === "landlord" ? "reminders" : "history")}><Bell size={18} /></button>}<button className="btn secondary viewSwitch" onClick={switchRole}><ArrowLeftRight size={16} /><span>{role === "tenant" ? "Landlord view" : "Tenant view"}</span></button></>}
          {portalToken && <button className="btn secondary viewSwitch" onClick={() => { localStorage.removeItem(activeTenantKey); location.assign("/screens/"); }}>Exit tenant preview</button>}
        </div>
      </header>
      <main id="main" ref={main} tabIndex={-1} className="mainContent">
        {guestRef ? activeWorkspace && tenant ? <TenantScreen workspace={w} lease={tenant} guest section="rent" open={setAction} go={go} change={change} /> : <div className="card"><Empty title="Demo payment link unavailable">Open a link for a sample lease, or use the browser where the lease was created.</Empty></div>
          : role === "lender" ? <LoanApplicationsScreen workspace={w} lender />
          : role === "tenant" ? tenant ? section === "score" ? <RentScoreScreen workspace={w} lease={tenant} go={go} /> : section === "loans" ? <LoanApplicationsScreen workspace={w} lease={tenant} /> : <TenantScreen key={tenant.id} workspace={w} lease={tenant} guest={false} section={section} open={setAction} go={go} change={change} /> : <div className="card"><Empty title="No tenants in this workspace">Assign a tenant in Landlord view to try the portal.</Empty></div>
          : section === "overview" ? <Overview workspace={w} month={month} setMonth={setMonth} onPayment={p => setAction({ kind: "payment", id: p.id })} onAssign={() => setAction({ kind: "assign" })} onSetup={kind => setAction({kind})} onExplore={() => switchWorkspace("urban")} go={go} />
          : <WorkspaceScreen key={w.id + section} workspace={w} section={section} open={setAction} go={go} change={change} />}
      </main>
    </div>
    {action && role !== "lender" && <DemoDialog key={action.kind + (action.id ?? "")} w={w} action={action} close={() => setAction(null)} open={setAction} change={change} go={go} context={guestRef ? "guest" : role} reset={reset} />}
    <div className="toastRegion" role="status" aria-live="polite">{toast && <div className="toast">{toast}<button className="iconBtn" aria-label="Dismiss message" onClick={() => setToast("")}><X size={16} /></button></div>}</div>
  </div>;
}
