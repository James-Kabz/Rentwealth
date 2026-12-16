const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),ts=require('typescript');
const dir=fs.mkdtempSync(path.join(os.tmpdir(),'rentwealth-credit-'));
for(const file of ['data','credit-data','verification-data','report-data','onboarding','tenant-invites'])fs.writeFileSync(path.join(dir,file+'.js'),ts.transpileModule(fs.readFileSync(path.join(__dirname,'../app/'+file+'.ts'),'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText);
const data=require(path.join(dir,'data.js')),credit=require(path.join(dir,'credit-data.js'));
const memory=new Map();global.localStorage={getItem:k=>memory.get(k)||null,setItem:(k,v)=>memory.set(k,String(v)),removeItem:k=>memory.delete(k)};
const checks=[];function check(name,passed){checks.push({name,passed});if(!passed)throw new Error(name);}
function throws(fn){try{fn();return false;}catch{return true;}}
function fixture({month='2026-07',parts=[[35000,'05']],plan,graceDays=0,funding='tenant',state='Confirmed'}={}){
 const w=structuredClone(data.seed()[0]),l={id:'fixture-lease',tenant:'Synthetic tenant',email:'fixture@example.test',unit:'u1',rent:35000,start:'2025-01-01',graceDays,plan};
 w.leases=[l];w.charges=[{id:'fixture-rent',lease:l.id,type:'Rent',amount:35000,month,due:month+'-05'}];w.payments=parts.map(([amount,day],i)=>({id:'fixture-pay-'+i,lease:l.id,amount,date:month+'-'+day,payer:l.tenant,method:'M-Pesa',state,fundingSource:funding,allocations:[{charge:'fixture-rent',amount}]}));return {w,l};
}
function score(options){const {w,l}=fixture(options);return credit.rentScore(w,l);}
check('Sample score uses the existing recorded payment outcomes',credit.rentScore(data.seed()[0],data.seed()[0].leases[0]).score===395);
check('Full on-time rent earns 25',score().score===525);
check('Four timely portions earn only one monthly award',score({parts:[[10000,'01'],[8000,'02'],[10000,'03'],[7000,'05']]}).score===525);
check('Late full payment earns one minus-15 outcome',score({parts:[[35000,'08']]}).score===485);
check('Unpaid portions at month end earn minus 30',score({parts:[[28000,'08']]}).score===470);
check('Arrears and late penalties do not stack',score({parts:[[7000,'12']]}).history[0].delta===-30);
check('A met approved plan earns 15',score({plan:{month:'2026-07',items:[{amount:10000,due:'2026-07-01'},{amount:25000,due:'2026-07-15'}]},parts:[[10000,'01'],[25000,'15']]}).score===515);
check('A missed milestone is late even if the final total is paid',score({plan:{month:'2026-07',items:[{amount:10000,due:'2026-07-01'},{amount:25000,due:'2026-07-15'}]},parts:[[10000,'02'],[25000,'15']]}).score===485);
check('Configured grace earns 10',score({graceDays:2,parts:[[35000,'06']]}).score===510);
check('Unagreed grace is not invented',score({parts:[[35000,'06']]}).score===485);
check('Lender-funded rent creates no positive reward',score({funding:'lender'}).score===500);
check('Lender funding does not remove a late penalty',score({funding:'lender',parts:[[35000,'08']]}).score===485);
check('Pending payments cannot support scoring',score({state:'Pending'}).score===470);
check('Reversed payments cannot support scoring',score({state:'Reversed'}).score===470);
check('The current month is provisional',score({month:'2026-12',parts:[[35000,'01']]}).score===500&&score({month:'2026-12'}).history[0].delta===null);
let f=fixture();f.w.charges.push({id:'utility',lease:f.l.id,type:'Utilities',amount:9000,month:'2026-07',due:'2026-07-01'});check('Non-rent arrears do not affect the rent score',credit.rentScore(f.w,f.l).score===525);
check('Re-reading evidence does not award the same month again',credit.rentScore(f.w,f.l).score===525&&credit.rentScore(f.w,f.l).score===525);
f=fixture();const later={...f.l,id:'new-lease',unit:'u2'};f.w.leases.push(later);f.w.charges.push({...f.w.charges[0],id:'aug-rent',lease:later.id,month:'2026-08',due:'2026-08-05'});f.w.payments.push({...f.w.payments[0],id:'aug-pay',lease:later.id,date:'2026-08-05',allocations:[{charge:'aug-rent',amount:35000}]});check('Moving units retains the same tenant history',credit.rentScore(f.w,later).score===550);
for(const paid of [true,false]){f=fixture();f.w.charges=[];f.w.payments=[];for(let i=0;i<18;i++){const m=new Date(Date.UTC(2025,i,1)).toISOString().slice(0,7),id='rent-'+m;f.w.charges.push({id,lease:f.l.id,type:'Rent',amount:35000,month:m,due:m+'-05'});if(paid)f.w.payments.push({id:'pay-'+m,lease:f.l.id,amount:35000,date:m+'-05',state:'Confirmed',allocations:[{charge:id,amount:35000}]});}check(paid?'Score ceiling is 850':'Score floor is 300',credit.rentScore(f.w,f.l).score===(paid?850:300));}

const verification=require(path.join(dir,'verification-data.js')),reports=require(path.join(dir,'report-data.js'));
global.window={dispatchEvent:()=>{}};
let w=data.seed()[0];
check('Seed property is approved for invitation and demo collections',verification.eligible(w,'acacia',true));
w.properties.push({id:'new-a',name:'New property A',location:'Nairobi'},{id:'new-b',name:'New property B',location:'Nairobi'});
check('An existing landlord approval does not approve a new property',!verification.eligible(w,'new-a'));
check('Direct invitation guard rejects unverified property',throws(()=>verification.assertProperty(w,'new-a')));
let application={applicant:'Synthetic Owner',country:'Kenya',capacity:'manager',reference:'SYNTHETIC-NEW',evidence:true,mandate:false};
check('Manager submission requires owner mandate',throws(()=>verification.saveVerification(w,'new-a',application,true)));
let v=verification.saveVerification(w,'new-a',{...application,mandate:true},true);
check('A submitted application cannot be self-edited',throws(()=>verification.saveVerification(w,'new-a',{...application,mandate:true},true)));
check('Approval cannot bypass review',throws(()=>verification.reviewVerification(v.id,verification.reviewerId,'approved','Demo reason')));
check('Reviewer role is required',throws(()=>verification.reviewVerification(v.id,'ordinary-admin','under_review','Demo reason')));
check('Review decisions require reasons',throws(()=>verification.reviewVerification(v.id,verification.reviewerId,'under_review','')));
verification.reviewVerification(v.id,verification.reviewerId,'under_review','Independent review started');
verification.reviewVerification(v.id,verification.reviewerId,'needs_information','Please add current mandate');
v=verification.saveVerification(w,'new-a',{...application,mandate:true},true);
check('Resubmission increments evidence version and preserves history',v.version===2&&v.events.length===4);
verification.reviewVerification(v.id,verification.reviewerId,'under_review','Checking revised evidence');
check('Approval requires independent checks',throws(()=>verification.reviewVerification(v.id,verification.reviewerId,'approved','Insufficient checks')));
verification.reviewVerification(v.id,verification.reviewerId,'approved','All authority checks simulated',{identity:true,authority:true,mandate:true,payout:true});
check('Approval enables property A only',verification.eligible(w,'new-a')&&!verification.eligible(w,'new-b'));
check('Changing the payout account invalidates collection readiness',!verification.eligible({...w,settings:{...w.settings,account:'Changed account'}},'acacia',true));
verification.reviewVerification(v.id,verification.reviewerId,'revoked','Authority withdrawn');
check('Revocation blocks invitations and checkout',!verification.eligible(w,'new-a')&&!verification.eligible(w,'new-a',true));
check('Revocation preserves rent payments and score evidence',credit.rentScore(w,w.leases[0]).score===395&&w.payments.length>0);
let rows=verification.readVerifications();rows=rows.map(x=>x.id===v.id?{...x,status:'submitted',applicantId:verification.reviewerId}:x);localStorage.setItem(verification.verificationKey,JSON.stringify(rows));
check('A reviewer cannot review their own application',throws(()=>verification.reviewVerification(v.id,verification.reviewerId,'under_review','Conflict')));
const shareInput={recipient:'Example bank officer',purpose:'External assessment',days:7,consent:true};
check('Report sharing requires explicit consent',throws(()=>reports.createShare(w,w.leases[0],{...shareInput,consent:false})));
const share=reports.createShare(w,w.leases[0],shareInput);
check('Share snapshots the actual rent score',reports.resolveShare(share.token).snapshot.score===395);
check('Other tenants cannot revoke a share',throws(()=>reports.revokeShare(share.token,'other-tenant')));
reports.revokeShare(share.token,credit.tenantSubject(w,w.leases[0]));
check('A revoked share is unavailable',reports.resolveShare(share.token)===null);
const expired=reports.createShare(w,w.leases[0],shareInput);localStorage.setItem(reports.sharesKey,JSON.stringify([{...expired,expiresAt:'2000-01-01T00:00:00Z'}]));
check('An expired share is unavailable',reports.resolveShare(expired.token)===null);

const invitation=require(path.join(dir,'tenant-invites.js'));
global.location={origin:'http://localhost'};
localStorage.removeItem(verification.verificationKey);const seedW=data.seed()[0];localStorage.setItem('rentwealth-pilot-screens-v1',JSON.stringify(data.seed()));
const link=invitation.createDemoInvitation(seedW,seedW.leases[0]);const token=new URL(link).searchParams.get('token');
let fixtureRows=verification.readVerifications();fixtureRows=fixtureRows.map(v=>v.propertyId==='acacia'?{...v,status:'revoked'}:v);localStorage.setItem(verification.verificationKey,JSON.stringify(fixtureRows));
check('Unaccepted invitation cannot activate after authority revocation',throws(()=>invitation.acceptDemoInvitation(token)));
fixtureRows=fixtureRows.map(v=>v.propertyId==='acacia'?{...v,status:'approved',expiresAt:'2000-01-01T00:00:00Z'}:v);localStorage.setItem(verification.verificationKey,JSON.stringify(fixtureRows));
check('Expired approval blocks checkout and invitations',!verification.eligible(seedW,'acacia')&&!verification.eligible(seedW,'acacia',true));
const report={passed:checks.filter(c=>c.passed).length,total:checks.length,checks};fs.writeFileSync(path.join(__dirname,'../docs/validation/prototype/credit-domain-validation.json'),JSON.stringify(report,null,2)+'\n');fs.rmSync(dir,{recursive:true,force:true});console.log(JSON.stringify({passed:report.passed,total:report.total}));
