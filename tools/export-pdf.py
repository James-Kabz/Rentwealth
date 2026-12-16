"""Build the client screen atlas from the verified browser captures."""
from pathlib import Path
import json
from PIL import Image
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import ImageReader, simpleSplit
from pypdf import PdfReader

root=Path(__file__).resolve().parents[1]
images=root/'output/playwright'
out=root/'output/pdf'
out.mkdir(exist_ok=True,parents=True)
for source,target in [('capture-log.txt','screen-validation.json'),('interaction-log.txt','interaction-validation.json'),('onboarding-log.txt','onboarding-validation.json'),('tenant-invite-log.txt','tenant-invite-validation.json'),('pagination-loans-log.txt','pagination-loans-validation.json')]:
    text=(images/source).read_text()
    assert '### Result\n' in text,text[:1000]
    value=text.split('### Result\n',1)[1].split('\n### ',1)[0].strip()
    data=json.loads(value)
    (images/target).write_text(json.dumps(data,indent=2)+'\n')
interaction=json.loads((images/'interaction-validation.json').read_text())
screens=json.loads((images/'screen-validation.json').read_text())
onboarding=json.loads((images/'onboarding-validation.json').read_text())
assert onboarding['passed']==onboarding['total']
tenant_invite=json.loads((images/'tenant-invite-validation.json').read_text())
assert tenant_invite['passed']==tenant_invite['total']
pagination_loans=json.loads((images/'pagination-loans-validation.json').read_text())
assert pagination_loans['passed']==pagination_loans['total']
domain=json.loads((root/'output/credit-domain-validation.json').read_text())
assert domain['passed']==domain['total']
assert interaction['passed']==interaction['total'] and not screens['pageErrors']
assert not any(s['horizontalOverflow'] or s['unlabelledControls'] for s in screens['screens'])
pdfmetrics.registerFont(TTFont('Arial','/System/Library/Fonts/Supplemental/Arial.ttf'))
pdfmetrics.registerFont(TTFont('ArialBold','/System/Library/Fonts/Supplemental/Arial Bold.ttf'))
info={
'00':('Pilot screen library','A clickable index to landlord setup, property operations and tenant rent payments.'),
'01':('Landlord registration','Name, email and password open the dashboard immediately. Property details are collected later. Account creation is simulated.'),
'02':('Your new workspace','The account opens an empty dashboard immediately. Optional property, unit and tenant setup can be postponed.'),
'03':('Add units later','Add units and monthly rents from the workspace when ready. This is separate from registration.'),
'04':('Tenant invitation and assignment','Invite and assign tenants later from the workspace. No tenant information is needed to create an account.'),
'05':('Collections overview','The landlord sees rent billed, confirmed collections, outstanding balances and overdue rent.'),
'06':('Property portfolio','A building-level view of the landlord portfolio and occupancy.'),
'07':('Unit inventory','View mixed layouts, individual rents and unit availability.'),
'08':('Residents and leases','Manage tenants and the units and rent terms assigned to them.'),
'09':('Monthly rent ledger','Every confirmed portion reduces the corresponding invoice balance.'),
'10':('Digital payment activity','See verified, pending and unmatched digital payment records.'),
'11':('Payment reconciliation','Resolve pending or unmatched collections and track settlement separately.'),
'12':('Tenant rent home','KES 35,000 monthly rent; KES 18,000 paid in portions; KES 17,000 still due.'),
'13':('Choose a rent portion','Choose KES 5,000, KES 10,000, the remaining balance or a custom amount.'),
'14':('Review the payment','Review KES 10,000 for this invoice and a resulting monthly balance of KES 7,000.'),
'15':('Awaiting confirmation','The rent balance stays unchanged until the payment is confirmed. No phone prompt is sent in this demo.'),
'16':('Payment confirmed and receipt','The simulated confirmation gives KES 28,000 paid and KES 7,000 remaining. A receipt is available.'),
'17':('Tenant payment history','The tenant can review past payments, including the newly confirmed portion.'),
'18':('Payment still pending','Pending payments do not reduce the rent balance. Payment status and settlement are distinct.'),
'19':('Payment unsuccessful','A failed payment leaves the balance unchanged and gives the tenant a retry action.'),
'20':('Mobile: tenant rent','A mobile rent summary with progress and stacked charges, keeping balances and actions visible.'),
'21':('Mobile: choose a portion','The primary tenant payment task fits a narrow viewport.'),
'22':('Mobile: landlord setup','The same three-field signup on mobile, with no compulsory property setup.'),
'23':('Mobile: landlord overview','The landlord workspace adapts to mobile, with the navigation available from the menu.'),
'24':('Landlord totals after payment','The same confirmed KES 10,000 portion updates December rent collections to KES 229,000.'),
'25':('Tenant invitation signup','The invitation supplies identity, assigned home and rent. The new tenant sets one password and continues.'),
'26':('Existing tenant sign-in','An existing user signs in and accepts the same invitation without entering property or rent again.'),
'27':('Assigned tenant dashboard','Acceptance opens the exact assigned lease and rent dashboard. Tenant and workspace pickers are absent.'),
'28':('Mobile tenant invitation','The one-field acceptance action stays above the fold, with the assigned home summarized beside the form.'),
'29':('Expired invitation recovery','An expired pending invitation requests a fresh link without exposing tenant home or rent details.'),
'30':('Landlord invitation ready','Creating a tenant lease prepares a shareable demo invitation. No email is sent by the prototype.'),
'31':('Mobile assigned home','The accepted tenant lands directly on the assigned home and partial rent-payment dashboard on mobile.'),
'32':('Tenant rent score','Monthly outcomes explain the illustrative score. Each completed month counts once; the current month is provisional.'),
'33':('Tenant loan applications','Track applications and their status. This sandbox does not issue or disburse loans.'),
'34':('New loan application and consent','The tenant provides a request and explicitly consents to sharing a frozen rent-history report with the demo lender.'),
'35':('Lender application queue','A separate lender workspace lists applications shared with that lender and supports review and status filtering.'),
'36':('Lender review','The reviewer sees the submitted evidence snapshot, adds a review note and can record an offer or decline.'),
'37':('Tenant offer review','The tenant sees the recorded offer and terms and may accept or withdraw. Funding remains a separate lender process.'),
'38':('Accepted loan offer','Acceptance retains the offered amount and terms. Status history remains available; no rent payment or disbursement is created.'),
'39':('Mobile rent score','The rent score, explanatory rules and monthly history adapt to a narrow viewport.'),
'40':('Mobile loan applications','The tenant can track applications and use pagination on mobile web; a native phone app is a later release.'),
'41':('Payments pagination','The second page displays the next ten records. Counts, page size and navigation remain visible.'),
}
files=sorted(images.glob('[0-9][0-9]-*.png'))
assert len(files)==42,len(files)
pdf=out/'RentWealth-Client-Pilot-Screens.pdf'
c=canvas.Canvas(str(pdf),pageCompression=1)
c.setTitle('RentWealth - Client pilot screens')
c.setAuthor('RentWealth')
c.setSubject('Client pilot: setup, partial rent payments, rent score, loan applications and lender review. Demo data only.')
for index,path in enumerate(files,1):
    code=path.name[:2];title,description=info[code]
    with Image.open(path) as img:iw,ih=img.size
    scale=.75
    w=iw*scale+48;h=ih*scale+132
    c.setPageSize((w,h))
    c.setFillColorRGB(.97,.965,.985);c.rect(0,0,w,h,fill=1,stroke=0)
    c.setFont('ArialBold',9);c.setFillColorRGB(.41,.27,.85)
    c.drawString(24,h-24,'RENTWEALTH / CLIENT PILOT')
    c.setFont('Arial',9);c.setFillColorRGB(.4,.37,.46)
    c.drawRightString(w-24,h-24,f'{index:02} / {len(files):02}')
    c.setFillColorRGB(.13,.105,.21);c.setFont('ArialBold',16)
    c.drawString(24,h-48,f'{code}. {title}')
    c.setFillColorRGB(.4,.37,.46);c.setFont('Arial',9)
    lines=simpleSplit(description,'Arial',9,w-48)
    for n,line in enumerate(lines):c.drawString(24,h-65-12*n,line)
    c.drawImage(ImageReader(str(path)),24,36,width=iw*scale,height=ih*scale)
    c.setFont('Arial',8);c.setFillColorRGB(.4,.37,.46)
    c.drawString(24,17,'Original RentWealth prototype | Fictional data | Payments simulated')
    c.bookmarkPage(code);c.addOutlineEntry(f'{code}. {title}',code,level=0)
    c.showPage()
c.save()
reader=PdfReader(str(pdf))
assert len(reader.pages)==len(files)
for page,path in zip(reader.pages,files):assert info[path.name[:2]][0] in page.extract_text()
(out/'pdf-validation.json').write_text(json.dumps({'pages':len(reader.pages),'images':len(files),'titles_verified':True},indent=2)+'\n')
print(json.dumps({'pdf':str(pdf),'pages':len(reader.pages),'bytes':pdf.stat().st_size,'interaction_checks':interaction['passed']},indent=2))
