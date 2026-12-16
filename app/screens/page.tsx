import { ArrowRight, Building2, House, Layers, Smartphone, Wallet } from "lucide-react";

const groups = [
  { name:"01 / Sign up, then settle in", icon:House, copy:"One short signup. Your dashboard opens immediately; property setup can wait.", screens:[
    ["01","Quick landlord signup","Name, email and password. No property details required.","/start/"],
    ["02","Your new workspace","An empty dashboard with optional setup you can do later.","/?screen=welcome"],
    ["03","Add units later","Set up unit layouts and rent from inside your workspace.","/?screen=setup-units"],
    ["04","Invite tenants later","Assign tenants and lease terms whenever you’re ready.","/?screen=setup-tenant"],
  ]},
  { name:"02 / Run the property", icon:Building2, copy:"A clear picture of every unit and every rent payment.",screens:[
    ["05","Collections overview","Billed, collected, outstanding and overdue rent.","/?screen=overview"],
    ["06","Property portfolio","Buildings, occupancy and their units.","/?screen=properties"],
    ["07","Unit inventory","Availability and layout in the same building.","/?screen=units"],
    ["08","Residents & leases","Tenant assignment and agreed rent.","/?screen=residents"],
    ["09","Monthly rent ledger","Track each invoice as portions arrive.","/?screen=invoices"],
    ["10","Digital payment activity","All payments and their verification status.","/?screen=payments"],
    ["11","Payment reconciliation","Resolve pending or unmatched transactions.","/?screen=reconciliation"],
  ]},
  { name:"03 / Tenant invitation", icon:House, copy:"Accept the invite and go straight to the home your landlord assigned.", screens:[
    ["16","Accept tenant invitation","Name, email, home and rent are already supplied. Set one password.","/invite/?token=demo-b04"],
    ["17","Invite recovery","An expired invitation asks for a new link without exposing the rent dashboard.","/invite/?token=demo-expired"],
  ]},
  { name:"04 / Pay rent in portions", icon:Wallet, copy:"KES 35,000 rent. KES 18,000 paid. KES 17,000 left.",screens:[
    ["12","Tenant rent home","See monthly rent, paid portions and the balance.","/?screen=tenant"],
    ["13","Choose a portion","Pay KES 5,000, KES 10,000 or a custom amount.","/?screen=pay"],
    ["14","Payment receipt","A receipt after a simulated confirmation.","/?screen=receipt"],
    ["15","Tenant payment history","A clear record of previous payments.","/?screen=history"],
  ]},
  { name:"05 / Rent score & loan applications", icon:Wallet, copy:"Included in the web MVP: rent behaviour, consented applications and lender review.",screens:[
    ["18","My rent score","Monthly rent outcomes and an explained 300–850 score.","/?screen=score"],
    ["19","Loan applications","Apply with consent and track lender review and offers.","/?screen=loans"],
    ["20","Lender review preview","Review shared reports and record application decisions.","/?screen=lender-review"],
  ]},
];
export default function Screens() {
  return <main className="screenLibrary"><header className="libraryHeader"><a href="/screens/" className="brand"><span className="brandMark"><House size={21} /></span>RentWealth<span className="brandDot">.</span></a><span className="demoBadge">Client pilot · Interactive screen set</span><a href="/?screen=overview" className="btn secondary">Open workspace <ArrowRight size={16} /></a></header>
    <section className="libraryHero"><div><span className="eyebrow">THE ONE-MONTH PILOT</span><h1>Good homes.<br />Simpler rent.<br /><em>One portion at a time.</em></h1><p>Start with a quick account signup and add your property details later. Then explore the tenant’s rent payment journey.</p><a href="/start/" className="btn primary">Start the walkthrough <ArrowRight size={17} /></a><small>Original RentWealth designs · Fictional data · Payments simulated</small></div><div className="libraryPreview"><div><span className="metricIcon violet"><Wallet size={21}/></span><span className="flatTag">December 2026</span></div><p>Amara’s monthly rent</p><h2>KES 35,000</h2><div className="previewPortions"><span>10,000<CheckIcon/></span><span>8,000<CheckIcon/></span><span className="nextPortion">Your next portion</span></div><div className="tenantTrack"><i style={{width:"51.43%"}} /></div><footer><span>KES 18,000 paid</span><strong>KES 17,000 left</strong></footer><p className="previewCaption">Every confirmed payment brings the balance down.</p></div></section>
    <div className="libraryMeta"><span><Layers size={18} /> {groups.reduce((sum,group) => sum+group.screens.length,0)} screen entry points</span><span><Smartphone size={18} /> Responsive tenant portal</span><span><Wallet size={18} /> Rent-first pilot scope</span></div>
    {groups.map(group => <section className="libraryGroup" key={group.name}><div className="libraryGroupHead"><span className="metricIcon violet"><group.icon size={20}/></span><div><h2>{group.name}</h2><p>{group.copy}</p></div></div><div className="screenCards">{group.screens.map(([id,title,copy,url]) => <a href={url} key={id} className="screenCard"><span className="screenNo">{id}</span><div><h3>{title}</h3><p>{copy}</p></div><ArrowRight size={19} /></a>)}</div></section>)}
    <footer className="libraryFoot"><strong>Built around rent payments.</strong><p>The pilot demonstrates setup, invoicing, partial payments, reconciliation, rent scoring and the loan-application journey. Rent scoring and loan applications with lender review are included in the web MVP. The native mobile application comes later.</p></footer>
  </main>;
}
function CheckIcon(){return <svg aria-hidden="true" width="15" height="15" viewBox="0 0 20 20" fill="none"><path d="m5 10 3 3 7-7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>}
