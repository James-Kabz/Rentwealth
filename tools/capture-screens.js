async (page) => {
  const captures = [
    ['00-screen-library','/screens/','Screen library'],
    ['01-landlord-registration','/start/','Landlord registration'],
    ['02-welcome-dashboard','/?screen=welcome','New workspace dashboard'],
    ['03-mixed-unit-layouts','/?screen=setup-units','Mixed unit layouts'],
    ['04-tenant-invitation','/?screen=setup-tenant','Tenant invitation and assignment'],
    ['05-collections-overview','/?screen=overview','Collections overview'],
    ['06-property-portfolio','/?screen=properties','Property portfolio'],
    ['07-unit-inventory','/?screen=units','Unit inventory'],
    ['08-residents-and-leases','/?screen=residents','Residents and leases'],
    ['09-rent-ledger','/?screen=invoices','Monthly rent ledger'],
    ['10-payment-activity','/?screen=payments','Digital payment activity'],
    ['11-reconciliation','/?screen=reconciliation','Payment reconciliation'],
    ['12-tenant-rent','/?screen=tenant','Tenant rent home'],
    ['13-choose-a-portion','/?screen=pay','Choose a portion'],
    ['17-tenant-history','/?screen=history','Tenant payment history'],
  ];
  const errors = []; page.on('pageerror', error => errors.push(error.message));
  await page.setViewportSize({width:1440,height:1000});
  await page.evaluate(() => localStorage.removeItem('rentwealth-pilot-screens-v1'));
  await page.evaluate(() => localStorage.removeItem('rentwealth-setup-later-welcome-preview'));
  const report = [];
  for (const [id,path,title] of captures) {
    await page.goto('http://127.0.0.1:4178'+path);
    await page.waitForLoadState('networkidle');
    if(path === '/start/') await page.getByRole('heading',{name:'Create your account.',exact:true}).waitFor();
    if(path.includes('screen=welcome')) await page.getByRole('heading',{name:'Your workspace is ready.',exact:true}).waitFor();
    if(['03-mixed-unit-layouts','04-tenant-invitation','13-choose-a-portion'].includes(id)) await page.getByRole('dialog').waitFor();
    const layout=await page.evaluate(()=>({
      horizontalOverflow: document.documentElement.scrollWidth>window.innerWidth+1,
      heading:document.querySelector('h1,h2')?.textContent,
      unlabelledControls:[...document.querySelectorAll('input:not([type=hidden]),select,textarea')].filter(el=>!el.labels?.length&&!el.getAttribute('aria-label')&&!el.getAttribute('aria-labelledby')).map(el=>el.outerHTML.slice(0,160))
    }));
    await page.screenshot({path:'output/playwright/'+id+'.png',fullPage:true,animations:'disabled'});
    report.push({id,title,path,viewport:'1440×1000',...layout});
  }
  return {screens:report,pageErrors:errors};
}
