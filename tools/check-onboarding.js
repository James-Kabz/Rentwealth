async (page) => {
  const checks=[];
  const check=(name,passed)=>{checks.push({name,passed});if(!passed)throw new Error(name);};
  await page.setViewportSize({width:1440,height:1000});
  await page.goto('http://127.0.0.1:4178/start/');
  await page.getByRole('heading',{name:'Create your account.',exact:true}).waitFor();
  check('Signup asks only for name, email and password',await page.locator('form input').count()===3);
  check('No property steps are required before registration',await page.locator('nav[aria-label="Setup progress"]').count()===0);
  await page.getByLabel('Full name',{exact:true}).fill('Alex Demo');
  await page.getByLabel('Email address',{exact:true}).fill('alex@example.test');
  await page.getByLabel('Password',{exact:false}).fill('preview-password-not-to-store');
  await page.getByRole('button',{name:'Create account',exact:true}).click();
  await page.getByRole('heading',{name:'Your workspace is ready.',exact:true}).waitFor();
  const state=await page.evaluate(()=>{
    const id=new URLSearchParams(location.search).get('workspace');
    const w=JSON.parse(localStorage.getItem('rentwealth-pilot-screens-v1')).find(w=>w.id===id);
    return {id,name:w.name,properties:w.properties.length,units:w.units.length,tenants:w.leases.length,payments:w.payments.length,
      leakedCredential:Object.keys(localStorage).filter(k=>k.startsWith('rentwealth-')).some(k=>localStorage.getItem(k).includes('preview-password-not-to-store')||localStorage.getItem(k).includes('alex@example.test'))};
  });
  check('Signup opens the dashboard without any extra setup screen',!!state.id&&state.id!=='urban');
  check('New workspace contains no sample properties, tenants or payments',state.properties===0&&state.units===0&&state.tenants===0&&state.payments===0);
  check('Password and email are not written to browser storage',!state.leakedCredential);
  await page.getByRole('button',{name:'Do this later',exact:true}).click();
  check('Setup can be dismissed while the dashboard stays accessible',await page.locator('.welcomeSetup').count()===0&&await page.getByRole('heading',{name:'Your workspace is ready.',exact:true}).isVisible());
  await page.reload();await page.waitForLoadState('networkidle');
  check('Deferred setup remains deferred after a refresh',await page.locator('.welcomeSetup').count()===0&&await page.getByRole('button',{name:'Show setup tips',exact:true}).isVisible());
  await page.getByRole('button',{name:'Properties',exact:true}).click();
  await page.getByRole('heading',{name:'Properties',exact:true}).waitFor();
  check('Properties can be opened later from normal navigation',await page.getByText('No properties yet',{exact:true}).isVisible());
  await page.getByRole('button',{name:'Add property',exact:true}).click();
  const dialog=page.getByRole('dialog');
  await dialog.getByLabel('Property name',{exact:true}).fill('Alex’s first building');
  await dialog.getByLabel('Location',{exact:true}).fill('Nairobi');
  await dialog.getByRole('button',{name:'Add property',exact:true}).click();
  await page.getByRole('heading',{name:'Alex’s first building',exact:true}).waitFor();
  check('Adding a property later does not force unit or tenant setup',await page.locator('dialog[open]').count()===0&&await page.getByRole('heading',{name:'Properties',exact:true}).isVisible());
  await page.goto('http://127.0.0.1:4178/');await page.waitForLoadState('networkidle');
  check('Returning to the app resumes the landlord’s own workspace',(await page.locator('.workspacePicker strong').innerText())==='Alex’s workspace');
  await page.setViewportSize({width:390,height:844});
  await page.goto('http://127.0.0.1:4178/start/');await page.waitForLoadState('networkidle');
  check('Short signup fits mobile without horizontal overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth+1));
  await page.goto('http://127.0.0.1:4178/?screen=welcome');await page.waitForLoadState('networkidle');
  check('Optional new-workspace dashboard fits mobile without overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth+1));
  return {checks,passed:checks.filter(c=>c.passed).length,total:checks.length};
}
