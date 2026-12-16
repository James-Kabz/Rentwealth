"use client";

import { ArrowUpRight, Download, ShieldCheck, TrendingUp } from "lucide-react";
import { csv, dateLabel, demoDate, money, type Lease, type Workspace } from "./data";
import { PaginatedRows } from "./pagination";
import { rentScore, tenantSubject } from "./credit-data";

const monthLabel=(month:string)=>dateLabel(month,{month:'long',year:'numeric'});

export function RentScoreScreen({workspace:w,lease:l,go}:{workspace:Workspace;lease:Lease;go:(s:string)=>void}){
  const result=rentScore(w,l);
  const rows=[...result.history].reverse();
  function exportReport(){csv('rentwealth-rent-score-report',[
    ['Demo rent behaviour report - not a bureau score'],['Tenant',l.tenant],['RentWealth score',result.score],['Policy','Draft 300-850 / baseline 500'],['Month','Rent billed KES','Paid by deadline KES','Balance at month close KES','Outcome','Points','Score'],
    ...result.history.map(m=>[m.month,m.rent,m.paidByDue,m.balance,m.outcome,m.delta??'Pending',m.score]),
  ]);}
  return <>
    <div className="pageHead"><div><h1>My rent score</h1><p>Your rent payment history, with a clear explanation of every monthly change.</p></div><button className="btn secondary" onClick={exportReport}><Download size={16}/> Export rent report</button></div>
    <div className="creditNotice"><ShieldCheck size={18}/><p>Illustrative RentWealth score · Draft policy · Demo records as of {dateLabel(demoDate)}. Only you can choose to share your report.</p></div>
    <div className="scoreOverview"><section className="card scoreCard"><span className="stepEyebrow">RENTWEALTH RENT SCORE</span><div className="scoreNumber">{result.score}<small>/ 850</small></div><span className="scoreRange">Range 300–850 · Starting score 500</span><div className="scoreTrack" role="img" aria-label={`Rent score ${result.score}, range 300 to 850`}><i style={{left:`${100*(result.score-300)/550}%`}}/></div><div className="scoreEndpoints"><span>300</span><span>500</span><span>850</span></div><p>Based on {result.completedMonths} completed demo rent months. Each month earns one outcome, regardless of how many portions you pay.</p><button className="btn secondary" onClick={()=>go('rent-report')}>Download or share report <ArrowUpRight size={16}/></button></section>
      <section className="card scoreContext"><div className="cardHead"><div><h2>Your payment record</h2><p>The facts behind your score</p></div><TrendingUp size={21}/></div><div className="scoreFacts"><div><span>Completed rent months</span><strong>{result.completedMonths}</strong></div><div><span>Months paid on time or to plan</span><strong>{result.onTimeMonths}</strong></div><div><span>Current earlier-rent arrears</span><strong>{money(result.currentArrears)}</strong></div><div><span>Report sharing</span><strong>You control access</strong></div></div><div className="scoreExplanation"><strong>{result.currentArrears ? 'Earlier balances need attention.' : result.completedMonths<6 ? 'Your history is still building.' : 'Your report is ready for review.'}</strong><p>Your report explains confirmed rent history. It is not a bureau score or a loan approval. You choose whether to share it outside RentWealth.</p></div></section></div>
    <section className="card scoreRules"><div className="cardHead"><div><h2>How the score changes</h2><p>One monthly outcome. Multiple on-time portions are welcome.</p></div></div><div className="ruleGrid">{[['Paid in full on time','+25'],['Approved plan met','+15'],['Within agreed grace','+10'],['Paid late','−15'],['Arrears carried','−30'],['Externally funded rent','0 reward']].map(([label,value])=><div key={label}><span>{label}</span><strong>{value}</strong></div>)}</div><p className="scoreRuleNote">Late and carried-arrears penalties do not stack. Grace applies only if agreed. Externally funded rent cannot manufacture positive points. The current month remains provisional until it closes.</p></section>
    <section className="card"><div className="cardHead"><div><h2>Monthly score history</h2><p>Confirmed rent allocations only; utilities and deposits are excluded.</p></div><span className="flatTag">{rows.length} months</span></div><PaginatedRows rows={rows} label="Score history" resetKey={tenantSubject(w,l)}>{visible=><div className="tableScroll"><table><thead><tr><th>Rent month</th><th>Rent billed</th><th>Paid by agreed deadline</th><th>Outcome</th><th>Points</th><th>Score</th></tr></thead><tbody>{visible.map(m=><tr key={m.month}><td>{monthLabel(m.month)}</td><td>{money(m.rent)}</td><td>{money(m.paidByDue)}</td><td>{m.outcome}</td><td className={m.delta!==null&&m.delta<0?'scoreNegative':'scorePositive'}>{m.delta===null?'Pending':`${m.delta>0?'+':''}${m.delta}`}</td><td className="amount">{m.score}</td></tr>)}</tbody></table></div>}</PaginatedRows></section>
  </>;
}
