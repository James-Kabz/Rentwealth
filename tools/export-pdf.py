"""Build the current screen atlas from tested browser captures."""
from pathlib import Path
import json
from reportlab.pdfgen import canvas
from reportlab.lib.utils import ImageReader
from PIL import Image
from pypdf import PdfReader
root=Path(__file__).resolve().parents[1]
rows=json.loads((root/'output/current-screens.json').read_text())
rows += [{'title':'Applicant synthetic evidence pack','file':'output/playwright/44-applicant-evidence.png'},{'title':'Independent property-authority review','file':'output/playwright/46-admin-review.png'},{'title':'Tenant-consented report snapshot','file':'output/playwright/48-shared-report.png'}]
output=root/'output/pdf/RentWealth-Client-Pilot-Screens.pdf'
output.parent.mkdir(exist_ok=True)
W,H=1600,1140
c=canvas.Canvas(str(output),pagesize=(W,H))
c.setTitle('RentWealth - Revised Client Pilot Screens')
for index,row in enumerate(rows,1):
 c.setFillColorRGB(.965,.957,.985);c.rect(0,0,W,H,fill=1,stroke=0)
 c.setFillColorRGB(.16,.10,.26);c.setFont('Helvetica-Bold',24);c.drawString(48,H-47,'RentWealth / '+row['title'])
 c.setFont('Helvetica',12);c.setFillColorRGB(.40,.33,.50);c.drawString(48,H-72,'Client pilot | Fictional records | Verification and payments simulated | Current viewport')
 file=root/row['file'];im=Image.open(file);iw,ih=im.size
 scale=min((W-96)/iw,(H-145)/ih);w,h=iw*scale,ih*scale
 c.drawImage(ImageReader(im),(W-w)/2,55+(H-145-h)/2,width=w,height=h)
 c.setFont('Helvetica',11);c.setFillColorRGB(.40,.33,.50);c.drawString(48,24,'Interactive walkthrough: https://rentwealth-pilot.vercel.app/screens/')
 c.drawRightString(W-48,24,f'{index:02d} / {len(rows):02d}');c.showPage()
c.save()
assert len(PdfReader(output).pages)==len(rows)
(root/'output/pdf/pdf-validation.json').write_text(json.dumps({'pages':len(rows),'source':'output/current-screens.json','scope':'rent, authority verification, super admin, tenant-controlled score and reports'},indent=2)+'\n')
print(output)
