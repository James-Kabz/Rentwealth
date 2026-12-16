async (page) => {
  const checks=[];const mobile=[];const errors=[];
  page.on('pageerror',error=>errors.push(error.message));
  function check(name,passed){checks.push({name,passed});if(!passed)throw new Error(name);}
  async function state(){return page.evaluate(()=>{const w=JSON.parse(localStorage.getItem('rentwealth-pilot-screens-v1'))[0];const paid=w.payments.filter(p=>p.state==='Confirmed').flatMap(p=>p.allocations).filter(a=>a.charge==='INV-61').reduce((s,a)=>s+a.amount,0);return {paid,balance:35000-paid,latest:w.payments[0],decemberCollected:w.charges.filter(c=>c.month==='2026-12'&&c.type==='Rent').reduce((sum,c)=>sum+w.payments.filter(p=>p.state==='Confirmed').flatMap(p=>p.allocations).filter(a=>a.charge===c.id).reduce((s,a)=>s+a.amount,0),0)}});}
  async function reset(){await page.evaluate(()=>localStorage.removeItem('rentwealth-pilot-screens-v1'));await page.goto('http://127.0.0.1:4178/?screen=pay');await page.waitForLoadState('networkidle');await page.getByRole('dialog').waitFor();}
  await page.setViewportSize({width:1440,height:1000});
  await reset();check('Tenant starts with KES 18,000 paid and KES 17,000 remaining',(await state()).balance===17000);
  await page.getByRole('spinbutton').fill('17001');
  check('An amount greater than the remaining balance is invalid',await page.getByRole('spinbutton').evaluate(el=>el.validity.rangeOverflow));
  await page.getByRole('button',{name:'KES 10,000',exact:true}).click();
  await page.screenshot({path:'output/playwright/13-choose-a-portion.png',fullPage:true,animations:'disabled'});
  await page.getByRole('button',{name:'Review payment',exact:true}).click();
  check('Review shows the KES 7,000 balance after a KES 10,000 portion',(await page.getByRole('dialog').innerText()).includes('KES 7,000'));
  await page.screenshot({path:'output/playwright/14-review-payment.png',fullPage:true,animations:'disabled'});
  await page.getByRole('button',{name:'Continue to demo checkout',exact:true}).click();
  check('Waiting for confirmation does not reduce the balance',(await state()).balance===17000);
  check('Focus remains inside the modal after changing steps',await page.evaluate(()=>document.querySelector('dialog[open]')?.contains(document.activeElement)));
  await page.screenshot({path:'output/playwright/15-awaiting-confirmation.png',fullPage:true,animations:'disabled'});
  await page.getByRole('button',{name:'Complete simulated payment',exact:true}).click();
  await page.getByRole('heading',{name:'Payment confirmed',exact:true}).waitFor();
  let s=await state();check('Confirmed portion gives KES 28,000 paid and KES 7,000 remaining',s.paid===28000&&s.balance===7000);
  check('Landlord totals include the same confirmed portion',s.decemberCollected===229000);
  check('Receipt is available for a confirmed payment',await page.getByRole('button',{name:'Download receipt',exact:true}).isVisible());
  await page.screenshot({path:'output/playwright/16-payment-confirmed.png',fullPage:true,animations:'disabled'});
  await page.keyboard.press('Escape');
  check('Escape closes the payment dialog',await page.locator('dialog[open]').count()===0);
  await page.getByRole('button',{name:'Landlord view',exact:true}).click();
  check('Landlord dashboard updates after the tenant payment',(await page.locator('.metricGrid').innerText()).includes('229,000'));
  await page.screenshot({path:'output/playwright/24-landlord-updated.png',fullPage:true,animations:'disabled'});
  await page.goto('http://127.0.0.1:4178/?screen=history');await page.waitForLoadState('networkidle');
  await page.screenshot({path:'output/playwright/17-tenant-history.png',fullPage:true,animations:'disabled'});
  for(const outcome of ['Pending','Failed']){
    await reset();await page.getByRole('button',{name:'KES 10,000',exact:true}).click();
    await page.getByText('Preview other payment outcomes',{exact:true}).click();
    await page.getByLabel('Simulated result').selectOption(outcome);
    await page.getByRole('button',{name:'Review payment',exact:true}).click();
    await page.getByRole('button',{name:'Continue to demo checkout',exact:true}).click();
    await page.getByRole('button',{name:`Simulate ${outcome.toLowerCase()} result`,exact:true}).click();
    const heading=outcome==='Pending'?'Payment is pending':'Payment unsuccessful';
    await page.getByRole('heading',{name:heading,exact:true}).waitFor();
    s=await state();check(`${outcome} payment leaves KES 17,000 remaining`,s.balance===17000&&s.latest.state===outcome);
    if(outcome==='Failed')check('A failed payment offers retry',await page.getByRole('button',{name:'Try again',exact:true}).isVisible());
    await page.screenshot({path:`output/playwright/${outcome==='Pending'?'18-payment-pending':'19-payment-failed'}.png`,fullPage:true,animations:'disabled'});
  }
  await page.evaluate(()=>localStorage.removeItem('rentwealth-pilot-screens-v1'));
  await page.setViewportSize({width:390,height:844});
  for(const [id,path] of [['20-mobile-tenant','/?screen=tenant'],['21-mobile-payment','/?screen=pay'],['22-mobile-onboarding','/start/'],['23-mobile-landlord','/?screen=overview']]){
    await page.goto('http://127.0.0.1:4178'+path);await page.waitForLoadState('networkidle');
    if(id==='21-mobile-payment')await page.getByRole('dialog').waitFor();
    const layout=await page.evaluate(()=>({horizontalOverflow:document.documentElement.scrollWidth>window.innerWidth+1,unlabelledControls:[...document.querySelectorAll('input:not([type=hidden]),select,textarea')].filter(el=>!el.labels?.length&&!el.getAttribute('aria-label')&&!el.getAttribute('aria-labelledby')).length}));
    check(`${id}: no page overflow and inputs have labels`,!layout.horizontalOverflow&&layout.unlabelledControls===0);
    await page.screenshot({path:'output/playwright/'+id+'.png',fullPage:id!=='21-mobile-payment',animations:'disabled'});mobile.push({id,...layout});
  }
  check('No browser page errors occurred',errors.length===0);
  return {checks,mobile,pageErrors:errors,passed:checks.filter(x=>x.passed).length,total:checks.length};
}
