import { seed, type Workspace } from "./data";

export type VerificationStatus = 'draft'|'submitted'|'under_review'|'needs_information'|'approved'|'rejected'|'withdrawn'|'expired'|'revoked';
export type VerificationEvent = {at:string;actor:string;status:VerificationStatus;note:string;version:number};
export type Verification = {
  id:string;workspaceId:string;workspaceName:string;propertyId:string;propertyName:string;
  applicantId:string;applicant:string;country:string;capacity:'owner'|'company'|'manager';
  reference:string;evidence:boolean;mandate:boolean;version:number;status:VerificationStatus;
  checks:{identity:boolean;authority:boolean;mandate:boolean;payout:boolean};
  payoutAccount?:string;payoutMethod?:string;expiresAt?:string;events:VerificationEvent[];
};
export const verificationKey='rentwealth-verification-v1';
export const verificationEvent='rentwealth-verification-changed';
export const reviewerId='platform-reviewer-demo';
export const statusName=(s:VerificationStatus)=>({draft:'Draft',submitted:'Submitted',under_review:'Under review',needs_information:'Needs information',approved:'Approved',rejected:'Rejected',withdrawn:'Withdrawn',expired:'Expired',revoked:'Revoked'}[s]);
const blankChecks=()=>({identity:false,authority:false,mandate:false,payout:false});
const timestamp=()=>new Date().toISOString();
export function verificationSeeds():Verification[]{
  const known=[['urban','Urban Living','acacia','Acacia Heights'],['urban','Urban Living','ridge','Westlands Ridge'],['urban','Urban Living','palm','Palm Court'],['heritage','Heritage Homes','hill','Hillview Apartments']];
  const approved:Verification[]=known.map(([workspaceId,workspaceName,propertyId,propertyName],i)=>({id:'RW-V'+(100+i),workspaceId,workspaceName,propertyId,propertyName,applicantId:'owner:'+workspaceId,applicant:i===3?'Heritage management team':'Lilian Wambui',country:'Kenya',capacity:i===3?'manager':'owner',reference:'SYNTHETIC-'+propertyId.toUpperCase(),evidence:true,mandate:true,version:1,status:'approved',checks:{identity:true,authority:true,mandate:true,payout:true},payoutAccount:'Demo collection account',payoutMethod:'M-Pesa',expiresAt:'2030-12-31T23:59:59Z',events:[{at:'2026-12-01T09:00:00Z',actor:reviewerId,status:'approved',note:'Pre-approved fictional pilot fixture. Identity, property authority and payout checks simulated.',version:1}]}));
  const pending:Verification[]=Array.from({length:9},(_,i)=>({id:'RW-V'+(201+i),workspaceId:'sample-agency-'+i,workspaceName:i%2?'Nuru Property Agency':'Sample landlord '+(i+1),propertyId:'sample-property-'+i,propertyName:['Riverside Court','Maua Gardens','Savannah Residences'][i%3]+' '+(i+1),applicantId:'owner:sample-'+i,applicant:['David Kamau','Asha Njeri','Moses Otieno'][i%3],country:'Kenya',capacity:i%2?'manager':'owner',reference:'SYNTHETIC-REF-'+(i+1),evidence:true,mandate:!!(i%2),version:1,status:i===1?'needs_information':i===2?'under_review':'submitted',checks:blankChecks(),events:[{at:'2026-12-08T09:00:00Z',actor:'owner:sample-'+i,status:'submitted',note:'Fictional application submitted for manual review.',version:1},...(i===1?[{at:'2026-12-09T10:00:00Z',actor:reviewerId,status:'needs_information' as VerificationStatus,note:'Please provide a current owner management mandate.',version:1}]:[])]}));
  return [...pending,...approved];
}
export function readVerifications():Verification[]{const raw=localStorage.getItem(verificationKey);if(!raw)return verificationSeeds();const rows=JSON.parse(raw);if(!Array.isArray(rows))throw new Error('Verification records are unavailable.');return rows;}
function write(rows:Verification[]){localStorage.setItem(verificationKey,JSON.stringify(rows));window.dispatchEvent(new Event(verificationEvent));}
export function propertyVerification(workspaceId:string,propertyId:string){return readVerifications().find(v=>v.workspaceId===workspaceId&&v.propertyId===propertyId);}
export function eligible(w:Workspace,propertyId:string,collection=false):boolean{
  const v=propertyVerification(w.id,propertyId);
  return !!(v&&v.status==='approved'&&v.checks.identity&&v.checks.authority&&(v.capacity!=='manager'||v.checks.mandate)&&v.expiresAt&&Date.parse(v.expiresAt)>Date.now()&&(!collection||(v.checks.payout&&!!w.settings.account.trim()&&w.settings.account!=='Not configured'&&v.payoutAccount===w.settings.account&&v.payoutMethod===w.settings.method)));
}
export function assertProperty(w:Workspace,propertyId:string,collection=false){
  if(!w.properties.some(p=>p.id===propertyId)||!eligible(w,propertyId,collection))throw new Error(collection?'Collections paused: property authority and payout setup must be approved. Your receipts remain available. This block must not lower your rent score.':'Verify identity and ownership or management authority for this property before issuing a lease or tenant invitation.');
}
export type ApplicationInput=Pick<Verification,'applicant'|'country'|'capacity'|'reference'|'evidence'|'mandate'>;
export function saveVerification(w:Workspace,propertyId:string,input:ApplicationInput,submit:boolean){
  const property=w.properties.find(p=>p.id===propertyId);if(!property)throw new Error('Choose a property in this workspace.');
  const rows=readVerifications();const old=rows.find(v=>v.workspaceId===w.id&&v.propertyId===propertyId);
  if(old&&['submitted','under_review','approved','revoked'].includes(old.status))throw new Error('This application is locked. Review its status or contact support.');
  if(submit&&(!input.applicant.trim()||!input.country.trim()||!input.reference.trim()||!input.evidence||(input.capacity==='manager'&&!input.mandate)))throw new Error('Complete the applicant, country, property reference and synthetic evidence. Managers also need an owner mandate.');
  const version=old?(old.status==='draft'?old.version:old.version+1):1;
  const status:VerificationStatus=submit?'submitted':'draft';
  const row:Verification={...input,id:old?.id||'RW-V-'+crypto.randomUUID().slice(0,8),workspaceId:w.id,workspaceName:w.name,propertyId,propertyName:property.name,applicantId:'owner:'+w.id,version,status,checks:blankChecks(),events:[...(old?.events||[]),{at:timestamp(),actor:'owner:'+w.id,status,note:submit?'Submitted synthetic identity and property-authority pack for review.':'Draft application saved.',version}]};
  write([row,...rows.filter(v=>v.id!==row.id)]);return row;
}
export function reviewVerification(id:string,actor:string,next:VerificationStatus,note:string,checks=blankChecks()){
  if(actor!==reviewerId)throw new Error('A designated verification reviewer is required.');
  const rows=readVerifications(),old=rows.find(v=>v.id===id);if(!old)throw new Error('Application not found.');
  if(old.applicantId===actor)throw new Error('You cannot review your own application.');
  const allowed:Partial<Record<VerificationStatus,VerificationStatus[]>>={submitted:['under_review'],under_review:['approved','needs_information','rejected'],approved:['approved','revoked']};
  if(!allowed[old.status]?.includes(next))throw new Error('This application has changed. Open its latest version.');
  if(!note.trim())throw new Error('Record the reason for this decision.');
  if(next==='approved'&&(!old.evidence||(old.capacity==='manager'&&!old.mandate)||!checks.identity||!checks.authority||(old.capacity==='manager'&&!checks.mandate)))throw new Error('Complete the independent identity and property-authority checks, including a manager mandate where required.');
  const workspaces:Workspace[]=JSON.parse(localStorage.getItem('rentwealth-pilot-screens-v1')||JSON.stringify(seed()));
  const workspace=workspaces.find(w=>w.id===old.workspaceId);
  if(next==='approved'&&checks.payout&&workspace&&workspace.settings.account==='Not configured')throw new Error('Configure the demo collection account in landlord settings before marking the payout check complete. You can approve authority without enabling payout.');
  const row:Verification={...old,status:next,payoutAccount:next==='approved'?workspace?.settings.account||'Demo collection account':old.payoutAccount,payoutMethod:next==='approved'?workspace?.settings.method||'M-Pesa':old.payoutMethod,checks:next==='approved'?checks:old.checks,expiresAt:next==='approved'?new Date(Date.now()+365*86400000).toISOString():old.expiresAt,events:[...old.events,{at:timestamp(),actor,status:next,note:note.trim(),version:old.version}]};
  write(rows.map(v=>v.id===id?row:v));return row;
}
export function withdrawVerification(id:string,workspaceId:string){const rows=readVerifications();const old=rows.find(v=>v.id===id&&v.workspaceId===workspaceId);if(!old||!['draft','submitted','needs_information','rejected'].includes(old.status))throw new Error('This application cannot be withdrawn now.');const row:Verification={...old,status:'withdrawn',events:[...old.events,{at:timestamp(),actor:'owner:'+workspaceId,status:'withdrawn',note:'Applicant withdrew the application.',version:old.version}]};write(rows.map(v=>v.id===id?row:v));}
