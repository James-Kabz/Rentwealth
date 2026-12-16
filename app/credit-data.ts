import { demoDate, demoMonth, dueDate, type Lease, type Workspace } from "./data";

export type ScoreMonth = { month:string; rent:number; paidByDue:number; paidAtClose:number; balance:number; outcome:string; delta:number|null; score:number; funded:boolean };
const addDays=(value:string,days:number)=>{const d=new Date(value+'T00:00:00Z');d.setUTCDate(d.getUTCDate()+days);return d.toISOString().slice(0,10);};
export const tenantSubject=(w:Workspace,l:Lease)=>w.id+':'+l.email.toLowerCase();
export function rentScore(w:Workspace,tenant:Lease) {
  const leases=w.leases.filter(l=>l.email.toLowerCase()===tenant.email.toLowerCase());
  const leaseIds=new Set(leases.map(l=>l.id));
  const rent=w.charges.filter(c=>c.type==='Rent'&&leaseIds.has(c.lease)&&c.month<=demoMonth);
  const months=[...new Set(rent.map(c=>c.month))].sort();
  let score=500;
  const history:ScoreMonth[]=months.map(month=>{
    const charges=rent.filter(c=>c.month===month);
    const end=new Date(Date.UTC(Number(month.slice(0,4)),Number(month.slice(5)),0)).toISOString().slice(0,10);
    const cutoff=month<demoMonth ? end : demoDate;
    const evidence=w.payments.filter(p=>p.state==='Confirmed'&&p.date<=cutoff).flatMap(p=>p.allocations.map(a=>({...a,date:p.date,fundingSource:p.fundingSource||'tenant'})));
    const sumAt=(id:string,date:string)=>evidence.filter(a=>a.charge===id&&a.date<=date).reduce((sum,a)=>sum+a.amount,0);
    const amount=charges.reduce((sum,c)=>sum+c.amount,0);
    const paidByDue=charges.reduce((sum,c)=>sum+Math.min(c.amount,sumAt(c.id,dueDate(w,c))),0);
    const paidAtClose=charges.reduce((sum,c)=>sum+Math.min(c.amount,sumAt(c.id,cutoff)),0);
    const balance=Math.max(0,amount-paidAtClose);
    const funded=evidence.some(a=>a.fundingSource==='lender'&&charges.some(c=>c.id===a.charge));
    const plans=leases.map(l=>l.plan).filter(p=>p?.month===month);
    const milestonesMet=plans.length>0&&charges.every(c=>{
      const plan=leases.find(l=>l.id===c.lease)?.plan;
      if(!plan||plan.month!==month)return sumAt(c.id,c.due)>=c.amount;
      return plan.items.every((item,i)=>sumAt(c.id,item.due)>=plan.items.slice(0,i+1).reduce((s,x)=>s+x.amount,0));
    });
    const missedPlan=plans.length>0&&!milestonesMet;
    const grace=charges.every(c=>{
      const days=leases.find(l=>l.id===c.lease)?.graceDays||0;
      return days>0&&sumAt(c.id,addDays(c.due,days))>=c.amount;
    });
    let outcome='In progress';let delta:number|null=null;
    if(month<demoMonth){
      if(balance>0){outcome='Arrears carried';delta=-30;}
      else if(missedPlan){outcome='Late payment';delta=-15;}
      else if(paidByDue<amount&&!milestonesMet&&!grace){outcome='Late payment';delta=-15;}
      else if(funded){outcome='Lender funded · no reward';delta=0;}
      else if(milestonesMet){outcome='Installment plan met';delta=15;}
      else if(paidByDue<amount&&grace){outcome='Within agreed grace';delta=10;}
      else {outcome='Paid on time';delta=25;}
      score=Math.max(300,Math.min(850,score+delta));
    }
    return {month,rent:amount,paidByDue,paidAtClose,balance,outcome,delta,score,funded};
  });
  const completed=history.filter(m=>m.delta!==null);
  const currentArrears=rent.filter(c=>c.month<demoMonth).reduce((sum,c)=>{
    const paid=w.payments.filter(p=>p.state==='Confirmed'&&p.date<=demoDate).flatMap(p=>p.allocations).filter(a=>a.charge===c.id).reduce((n,a)=>n+a.amount,0);
    return sum+Math.max(0,c.amount-paid);
  },0);
  return {score,history,completedMonths:completed.length,onTimeMonths:completed.filter(m=>m.outcome==='Paid on time'||m.outcome==='Installment plan met').length,currentArrears,baseline:500,floor:300,ceiling:850};
}
