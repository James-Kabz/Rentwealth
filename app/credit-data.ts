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

export type LoanStatus='submitted'|'reviewing'|'offered'|'accepted'|'declined'|'withdrawn';
export type DemoLoan = {id:string;key:string;subject:string;tenantName:string;tenantEmail:string;workspaceId:string;leaseId:string;partnerId:string;amount:number;termMonths:number;purpose:string;status:LoanStatus;score:number;recordedMonths:number;arrears:number;factsAsOf:string;report:ScoreMonth[];consentedAt:string;submittedAt:string;offerAmount?:number;offerTerms?:string;events:{status:LoanStatus;at:string;note:string}[]};
export const loansKey='rentwealth-loan-applications-v1';
export const demoPartner='pilot-lender-sandbox';
export function readLoans():DemoLoan[]{const raw=localStorage.getItem(loansKey);if(!raw)return [];const parsed=JSON.parse(raw);return Array.isArray(parsed)?parsed:[];}
export function submitLoan(w:Workspace,l:Lease,input:{amount:number;termMonths:number;purpose:string;consent:boolean;key:string}):DemoLoan{
  if(!input.consent)throw new Error('Consent is required to share your rent report with this lender.');
  if(!Number.isSafeInteger(input.amount)||input.amount<=0||!Number.isInteger(input.termMonths)||input.termMonths<1||input.termMonths>60||!input.purpose.trim())throw new Error('Enter a valid amount, repayment period and purpose.');
  const loans=readLoans();const existing=loans.find(a=>a.key===input.key&&a.subject===tenantSubject(w,l));if(existing)return existing;
  const snapshot=rentScore(w,l);const now=new Date().toISOString();
  const row:DemoLoan={id:'RW-LA-'+crypto.randomUUID().slice(0,8).toUpperCase(),key:input.key,subject:tenantSubject(w,l),tenantName:l.tenant,tenantEmail:l.email,workspaceId:w.id,leaseId:l.id,partnerId:demoPartner,amount:input.amount,termMonths:input.termMonths,purpose:input.purpose.trim(),status:'submitted',score:snapshot.score,recordedMonths:snapshot.completedMonths,arrears:snapshot.currentArrears,factsAsOf:demoDate,report:snapshot.history,consentedAt:now,submittedAt:now,events:[{status:'submitted',at:now,note:'Tenant consented to share this rent report for the application. Demo submission only.'}]};
  localStorage.setItem(loansKey,JSON.stringify([row,...loans]));return row;
}
const transitions:Record<LoanStatus,LoanStatus[]>={submitted:['reviewing','withdrawn'],reviewing:['offered','declined','withdrawn'],offered:['accepted','withdrawn'],accepted:[],declined:[],withdrawn:[]};
export function transitionLoan(id:string,next:LoanStatus,note:string,actor:'tenant'|'lender',subject?:string,offer?:{amount:number;terms:string}):DemoLoan{
  const loans=readLoans();const row=loans.find(l=>l.id===id);
  if(!row||!transitions[row.status].includes(next))throw new Error('This application has changed. Review its current status.');
  if(actor==='tenant'&&(row.subject!==subject||!['accepted','withdrawn'].includes(next)))throw new Error('This action is unavailable for this application.');
  if(actor==='lender'&&(row.partnerId!==demoPartner||!['reviewing','offered','declined'].includes(next)))throw new Error('This application is unavailable to the demo lender.');
  if(!note.trim())throw new Error('Enter a note explaining this update.');
  if(next==='offered'&&(!offer||!Number.isSafeInteger(offer.amount)||offer.amount<=0||offer.amount>row.amount||!offer.terms.trim()))throw new Error('Enter a positive offer amount up to the requested amount and provide the terms.');
  const updated={...row,status:next,offerAmount:offer?.amount??row.offerAmount,offerTerms:offer?.terms??row.offerTerms,events:[...row.events,{status:next,at:new Date().toISOString(),note:note.trim()}]};
  localStorage.setItem(loansKey,JSON.stringify(loans.map(l=>l.id===id?updated:l)));return updated;
}
