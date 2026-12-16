const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),ts=require('typescript');
const dir=fs.mkdtempSync(path.join(os.tmpdir(),'rentwealth-credit-'));
for(const file of ['data','credit-data'])fs.writeFileSync(path.join(dir,file+'.js'),ts.transpileModule(fs.readFileSync(path.join(__dirname,'../app/'+file+'.ts'),'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText);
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
f=fixture();const before=JSON.stringify(f.w);const input={amount:20000,termMonths:3,purpose:'Synthetic purpose',consent:true,key:'submission-1'};
check('Application submission requires consent',throws(()=>credit.submitLoan(f.w,f.l,{...input,consent:false})));
const app=credit.submitLoan(f.w,f.l,input);check('Repeating a submission key does not duplicate the application',credit.submitLoan(f.w,f.l,input).id===app.id&&credit.readLoans().length===1);
check('An offer cannot bypass review',throws(()=>credit.transitionLoan(app.id,'offered','Synthetic note','lender',undefined,{amount:15000,terms:'Demo only'})));
check('A lender decision requires a note',throws(()=>credit.transitionLoan(app.id,'reviewing','','lender')));
credit.transitionLoan(app.id,'reviewing','Review started','lender');credit.transitionLoan(app.id,'offered','Demo offer','lender',undefined,{amount:15000,terms:'Synthetic terms only'});
check('Another tenant cannot accept this application',throws(()=>credit.transitionLoan(app.id,'accepted','Accept','tenant','another-subject')));
const accepted=credit.transitionLoan(app.id,'accepted','Accepted demonstration offer','tenant',credit.tenantSubject(f.w,f.l));
check('The accepted offer has an ordered status history',accepted.events.map(e=>e.status).join(',')==='submitted,reviewing,offered,accepted');
check('Offer acceptance never creates rent money or boosts the score',JSON.stringify(f.w)===before&&credit.rentScore(f.w,f.l).score===525);
check('Terminal decisions cannot silently return to review',throws(()=>credit.transitionLoan(app.id,'reviewing','Retry','lender')));
f.w.payments=[];check('An application retains the consented score snapshot',credit.readLoans()[0].score===525&&credit.rentScore(f.w,f.l).score===470);
const declinedApp=credit.submitLoan(f.w,f.l,{...input,key:'submission-decline'});
credit.transitionLoan(declinedApp.id,'reviewing','Review started','lender');
check('A reviewed application can be declined with a recorded reason',credit.transitionLoan(declinedApp.id,'declined','Demo affordability criteria not met','lender').status==='declined');
check('A declined decision is terminal',throws(()=>credit.transitionLoan(declinedApp.id,'offered','Later offer','lender',undefined,{amount:10000,terms:'Demo'})));
const withdrawnApp=credit.submitLoan(f.w,f.l,{...input,key:'submission-withdraw'});
check('A tenant can withdraw their own submitted application',credit.transitionLoan(withdrawnApp.id,'withdrawn','Tenant withdrew','tenant',credit.tenantSubject(f.w,f.l)).status==='withdrawn');
check('A withdrawn application cannot be reviewed',throws(()=>credit.transitionLoan(withdrawnApp.id,'reviewing','Review started','lender')));
const report={passed:checks.filter(c=>c.passed).length,total:checks.length,checks};fs.writeFileSync(path.join(__dirname,'../output/credit-domain-validation.json'),JSON.stringify(report,null,2)+'\n');fs.rmSync(dir,{recursive:true,force:true});console.log(JSON.stringify({passed:report.passed,total:report.total}));
