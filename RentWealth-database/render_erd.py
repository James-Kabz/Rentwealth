"""Deterministic full-column ERD, editable draw.io, and vector PDF atlas."""
from pathlib import Path
from html import escape
from math import ceil
from itertools import islice
from xml.etree.ElementTree import Element, SubElement, ElementTree
import subprocess,json
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import reportlab
font_root=Path('/System/Library/Fonts/Supplemental')
regular=font_root/'Arial.ttf';bold=font_root/'Arial Bold.ttf'
if not regular.exists():
    font_root=Path(reportlab.__file__).parent/'fonts'
    regular=font_root/'Vera.ttf';bold=font_root/'VeraBd.ttf'
pdfmetrics.registerFont(TTFont('RWArial',str(regular)))
pdfmetrics.registerFont(TTFont('RWArialBold',str(bold)))
from reportlab.lib.pagesizes import A1
from reportlab.lib.colors import HexColor
from model import TABLES,MODULES,reference_columns,reference_is_unique,validate_model

OUT=Path(__file__).parent
BG='#f4f7f6';INK='#183c32';MUTED='#546d65';BORDER='#b9cfc5'
COLORS=['#0c7252','#394d77','#145d78','#705021','#5e477b','#0a6b69','#4a537c','#865020','#315c48','#744b8f','#1b5d82','#6d5c3e']
TW=416;GAP=50
def row_height(c):return 40 if c.ref else 25
def table_height(t):return 52+sum(row_height(c) for c in t.columns)+12
def layout(names,cols=3):
    boxes={};y=0
    for start in range(0,len(names),cols):
        group=names[start:start+cols];h=max(table_height(TABLES[n]) for n in group)
        for j,name in enumerate(group):boxes[name]=(j*(TW+GAP),y,TW,table_height(TABLES[name]))
        y+=h+60
    return boxes,cols*TW+(cols-1)*GAP,max(1,y-60)
def col_y(t,col):
    y=52
    for c in t.columns:
        if c.name==col:return y+13
        y+=row_height(c)
    raise KeyError((t.name,col))
def relation_target(t,c):
    target,local,remote=reference_columns(t,c)
    return target,'id' if 'id' in remote else remote[0]
def svg_text(x,y,s,size=13,fill=INK,weight=400,anchor='start'):
    return f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{fill}" font-weight="{weight}" text-anchor="{anchor}">{escape(s)}</text>'
def table_svg(t,b,color):
    x,y,w,h=b;parts=[f'<g id="table-{t.name}"><title>{escape(t.description)}</title>',f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#fff" stroke="{BORDER}"/>',f'<path d="M{x+8} {y} H{x+w-8} Q{x+w} {y} {x+w} {y+8} V{y+40} H{x} V{y+8} Q{x} {y} {x+8} {y}" fill="{color}"/>',svg_text(x+12,y+25,t.name,15,'#fff',700)]
    yy=y+52
    for c in t.columns:
        key='PK ' if c.pk else ('FK ' if c.ref else ('UQ ' if c.unique else ''))
        if c.unique and c.ref:key='FK/UQ '
        parts += [svg_text(x+12,yy+13,key+c.name,12,INK,700 if c.pk else 400).replace('<text ',f'<text data-column="{t.name}.{c.name}" '),svg_text(x+w-12,yy+13,c.sql_type+(' !' if c.required else ' ?'),10,MUTED,anchor='end')]
        if c.ref:
            target,local,remote=reference_columns(t,c)
            tag=' [org+case]' if (c.name=='current_revision_id' and t.name=='verification_applications' or c.name=='revision_id' and t.name in ('verification_checks','verification_decisions','verification_evidence_documents')) else ' [org+currency]' if c.same_currency and 'organization_id' in local else (' [org]' if 'organization_id' in local else (' [currency]' if c.same_currency else ''))
            parts.append(svg_text(x+30,yy+28,'→ '+target.name+tag,10,'#225f87'))
        yy+=row_height(c)
        parts.append(f'<line x1="{x+10}" y1="{yy+y*0-3}" x2="{x+w-10}" y2="{yy-3}" stroke="#edf1ef"/>')
    parts.append('</g>');return '\n'.join(parts)

def edge_svg(t,c,boxes,index):
    target,key=relation_target(t,c)
    if target.name not in boxes:return ''
    x,y,w,h=boxes[t.name];xx,yy,ww,hh=boxes[target.name]
    sy=y+col_y(t,c.name);ty=yy+col_y(target,key)
    if abs(x-xx)<1:
        sx=x+w;tx=xx+ww;mid=x+w+14+(index%6)*4
    elif x<xx:sx=x+w;tx=xx;mid=(sx+tx)/2
    else:sx=x;tx=xx+ww;mid=(sx+tx)/2
    color='#89a6a0' if c.name=='organization_id' else '#647f9c'
    return f'<path data-fk="{t.name}.{c.name}" d="M{sx} {sy} H{mid} V{ty} H{tx}" fill="none" stroke="{color}" stroke-width="0.8" opacity="0.48" marker-end="url(#ref-arrow)"/>'

def make_svg(boxes,w,h,module_boxes=None,title='RentWealth complete entity relationship diagram',subtitle=''):
    s=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img"><title>{escape(title)}</title>',
       '<defs><marker id="ref-arrow" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="6" markerHeight="6" orient="auto"><path d="M1 1 L7 4 L1 7" fill="none" stroke="#54738c"/></marker></defs>',
       f'<rect width="{w}" height="{h}" fill="{BG}"/><g font-family="Arial,Helvetica,sans-serif">',svg_text(38,58,title,32,INK,700),svg_text(38,92,subtitle,16,MUTED),svg_text(38,123,'PK primary key  ·  FK foreign key → referenced table  ·  UQ unique  ·  ! required  ·  ? nullable  ·  [org+currency] = composite boundary',14,MUTED)]
    if module_boxes:
        for module,(x,y,mw,mh) in module_boxes.items():
            color=COLORS[list(MODULES).index(module)]
            s += [f'<rect x="{x}" y="{y}" width="{mw}" height="{mh}" rx="12" fill="#fff" stroke="{BORDER}"/>',svg_text(x+18,y+32,module[:2]+'  '+MODULES[module],19,color,700)]
    index=0
    for name in boxes:
        for c in TABLES[name].columns:
            if c.ref:s.append(edge_svg(TABLES[name],c,boxes,index));index+=1
    for name,b in boxes.items():s.append(table_svg(TABLES[name],b,COLORS[list(MODULES).index(TABLES[name].module)]))
    s.append('</g></svg>');return '\n'.join(s)

def draw_table_pdf(cv,t,b,color):
    x,y,w,h=b
    cv.setFillColor(HexColor('#ffffff'));cv.setStrokeColor(HexColor(BORDER));cv.roundRect(x,-y-h,w,h,8,fill=1,stroke=1)
    cv.setFillColor(HexColor(color));cv.rect(x,-y-40,w,40,fill=1,stroke=0)
    cv.setFillColor(HexColor('#ffffff'));cv.setFont('RWArialBold',15);cv.drawString(x+12,-y-25,t.name)
    yy=y+52
    for c in t.columns:
        key='PK ' if c.pk else ('FK ' if c.ref else ('UQ ' if c.unique else ''))
        if c.unique and c.ref:key='FK/UQ '
        cv.setFillColor(HexColor(INK));cv.setFont('RWArialBold' if c.pk else 'RWArial',12);cv.drawString(x+12,-yy-13,key+c.name)
        cv.setFillColor(HexColor(MUTED));cv.setFont('RWArial',10);cv.drawRightString(x+w-12,-yy-13,c.sql_type+(' !' if c.required else ' ?'))
        if c.ref:
            target,local,remote=reference_columns(t,c)
            tag=' [org+case]' if (c.name=='current_revision_id' and t.name=='verification_applications' or c.name=='revision_id' and t.name in ('verification_checks','verification_decisions','verification_evidence_documents')) else ' [org+currency]' if c.same_currency and 'organization_id' in local else (' [org]' if 'organization_id' in local else (' [currency]' if c.same_currency else ''))
            cv.setFillColor(HexColor('#225f87'));cv.drawString(x+30,-yy-28,'-> '+target.name+tag)
        yy+=row_height(c)
        cv.setStrokeColor(HexColor('#edf1ef'));cv.line(x+10,-yy+3,x+w-10,-yy+3)

def build():
    count,columns=validate_model();fkcount=len(json.loads((OUT/'schema-manifest.json').read_text())['foreign_keys']);module_layouts={}
    for m in MODULES:
        names=[t.name for t in TABLES.values() if t.module==m]
        module_layouts[m]=layout(names,3)
    master={};modules={};my=170;module_gap=50;module_w=3*TW+2*GAP+40
    keys=list(MODULES)
    for start in range(0,len(keys),3):
        group=keys[start:start+3];row_h=max(module_layouts[m][2]+90 for m in group)
        for j,m in enumerate(group):
            mx=38+j*(module_w+module_gap);local,lw,lh=module_layouts[m]
            modules[m]=(mx,my,module_w,lh+90)
            for n,(x,y,w,h) in local.items():master[n]=(mx+20+x,my+65+y,w,h)
        my+=row_h+50
    W=int(76+3*module_w+2*module_gap);H=int(my+30)
    svg=make_svg(master,W,H,modules,subtitle=f'{count} tables · {columns} columns · 12 modules · {fkcount} FK constraints (including case-scoped composite keys). Zoom to read; use the atlas for focused development.')
    (OUT/'rentwealth-full-erd.svg').write_text(svg)
    subprocess.run(['rsvg-convert',str(OUT/'rentwealth-full-erd.svg'),'-o',str(OUT/'rentwealth-full-erd.png')],check=True)
    # Vector PDF poster remains zoomable. Keep physical page edges within PDF limits.
    factor=min(1,14000/(max(W,H)*.75))
    subprocess.run(['rsvg-convert',str(OUT/'rentwealth-full-erd.svg'),'-f','pdf','-z',str(factor),'-o',str(OUT/'rentwealth-full-erd.pdf')],check=True)
    (OUT/'diagrams').mkdir(exist_ok=True)
    for m,(local,lw,lh) in module_layouts.items():
        shifted={n:(x+30,y+175,w,h) for n,(x,y,w,h) in local.items()}
        (OUT/'diagrams'/f'{m}.svg').write_text(make_svg(shifted,lw+60,lh+215,title=MODULES[m],subtitle='Every column shown. References outside this module remain named on FK rows.'))
    # Importable editable mxGraph diagram, with all columns and crow-foot connectors.
    mxfile=Element('mxfile',{'host':'app.diagrams.net','type':'device'});diagram=SubElement(mxfile,'diagram',{'name':'RentWealth complete ERD'})
    graph=SubElement(diagram,'mxGraphModel',{'dx':'1422','dy':'794','grid':'1','gridSize':'10','page':'0','connect':'1','arrows':'1'})
    root=SubElement(graph,'root');SubElement(root,'mxCell',{'id':'0'});SubElement(root,'mxCell',{'id':'1','parent':'0'})
    for n,b in master.items():
        t=TABLES[n];color=COLORS[list(MODULES).index(t.module)]
        val=f'<table style="width:100%;border-collapse:collapse;font-size:12px"><tr><th style="background:{color};color:white;padding:8px;text-align:left">{n}</th></tr>'
        for c in t.columns:
            tag=('PK ' if c.pk else ('FK ' if c.ref else ''))+c.name+' : '+c.sql_type+(' !' if c.required else ' ?')
            val+='<tr><td style="padding:3px 8px;border-bottom:1px solid #e4ece8">'+escape(tag)+(('<br><span style="font-size:10px;color:#225f87">→ '+escape(c.ref)+'</span>') if c.ref else '')+'</td></tr>'
        val+='</table>'
        cell=SubElement(root,'mxCell',{'id':n,'value':val,'style':'html=1;whiteSpace=wrap;overflow=fill;rounded=1;fillColor=#ffffff;strokeColor=#b9cfc5;align=left;verticalAlign=top;','vertex':'1','parent':'1'})
        SubElement(cell,'mxGeometry',{'x':str(b[0]),'y':str(b[1]),'width':str(b[2]),'height':str(b[3]),'as':'geometry'})
    i=0
    for t in TABLES.values():
        for c in t.columns:
            if not c.ref:continue
            target,local,remote=reference_columns(t,c);i+=1
            cell=SubElement(root,'mxCell',{'id':f'edge-{i}','value':c.name,'edge':'1','parent':'1','source':t.name,'target':target.name,
                'style':'edgeStyle=orthogonalEdgeStyle;html=1;strokeColor=#80979c;fontSize=9;'+('startArrow=ERzeroToOne;' if reference_is_unique(t,local) else 'startArrow=ERzeroToMany;')+('endArrow=ERmandOne;' if c.required else 'endArrow=ERzeroToOne;')+'rounded=0;'})
            SubElement(cell,'mxGeometry',{'relative':'1','as':'geometry'})
    ElementTree(mxfile).write(OUT/'rentwealth-full-erd.drawio',encoding='utf-8',xml_declaration=True)
    # Atlas: six tables per A1 portrait page. No tables split over pages.
    cv=canvas.Canvas(str(OUT/'rentwealth-erd-atlas.pdf'),pagesize=A1)
    cv.setTitle('RentWealth complete ERD and developer atlas');cv.setAuthor('RentWealth design proposal')
    PW,PH=A1;page=1;page_index=[]
    cv.setFillColor(HexColor(INK));cv.setFont('RWArialBold',38);cv.drawString(70,PH-100,'RentWealth database atlas')
    cv.setFont('RWArial',22);cv.drawString(70,PH-145,f'{count} tables / {columns} columns / {fkcount} foreign keys / PostgreSQL 17+')
    lines=[
      'Every business table and every column is shown. Read module by module.',
      'PK = primary key; FK = foreign key; UQ = unique; ! = required; ? = nullable.',
      '[org] and [org+currency] indicate enforced composite foreign-key boundaries.',
      'An arrow runs from the child foreign-key field to the referenced parent key.',
      'References off a page are named beneath the FK field; use the index below.',
      'Use rentwealth-full-erd.svg or the poster PDF for the entire connected schema.',
      'Use rentwealth.dbml or rentwealth-full-erd.drawio to edit the full ER diagram.',
      'The executable SQL also contains checks, exclusion constraints, triggers, RLS and views.',
      'Credit thresholds are proposed policy configuration, not guaranteed bank approval.',
      'All amounts use integer currency minor units; 300-850 is the internal RentWealth scale.',
    ]
    yy=PH-210
    for line in lines:cv.setFont('RWArial',20);cv.drawString(70,yy,line);yy-=42
    yy-=40;cv.setFont('RWArialBold',24);cv.drawString(70,yy,'Module index');yy-=45
    # Precalculate all page spans for a reliable printed index.
    next_page=2
    for m,title in MODULES.items():
        names=[t.name for t in TABLES.values() if t.module==m];pages=ceil(len(names)/6)
        cv.setFont('RWArial',20);cv.drawString(70,yy,f'{m[:2]}  {title}');cv.drawRightString(PW-70,yy,f'pages {next_page}-{next_page+pages-1}');yy-=40
        next_page+=pages
    cv.showPage()
    for m,title in MODULES.items():
        names=[t.name for t in TABLES.values() if t.module==m]
        for start in range(0,len(names),6):
            page+=1;subset=names[start:start+6];boxes,w,h=layout(subset,2);scale=min(1.7,(PW-140)/w,(PH-230)/h)
            cv.setFillColor(HexColor(COLORS[list(MODULES).index(m)]));cv.setFont('RWArialBold',30);cv.drawString(65,PH-68,m[:2]+'  '+title)
            cv.setFillColor(HexColor(MUTED));cv.setFont('RWArial',16);cv.drawString(65,PH-102,f'Tables {start+1}-{start+len(subset)} of {len(names)} in this module. FK targets outside this page are named in each field.')
            cv.saveState();cv.translate(65,PH-150);cv.scale(scale,scale)
            for n,b in boxes.items():
                t=TABLES[n]
                for c in t.columns:
                    if not c.ref:continue
                    target,key=relation_target(t,c)
                    if target.name not in boxes:continue
                    x,y,ww,hh=b;xx,yy,tww,th=boxes[target.name];sy=y+col_y(t,c.name);ty=yy+col_y(target,key)
                    sx=x+ww if x<=xx else x;tx=xx if x<xx else xx+tww;mid=(sx+tx)/2 if x!=xx else x+ww+18
                    cv.setStrokeColor(HexColor('#9fb4b3'));cv.setLineWidth(.7)
                    path=cv.beginPath();path.moveTo(sx,-sy);path.lineTo(mid,-sy);path.lineTo(mid,-ty);path.lineTo(tx,-ty);cv.drawPath(path)
                    sign=1 if tx>mid else -1;cv.line(tx,-ty,tx-sign*6,-ty+3);cv.line(tx,-ty,tx-sign*6,-ty-3)
            for n,b in boxes.items():draw_table_pdf(cv,TABLES[n],b,COLORS[list(MODULES).index(m)])
            cv.restoreState();cv.setFont('RWArial',14);cv.setFillColor(HexColor(MUTED));cv.drawString(65,52,'PK / FK / UQ    ! required    ? nullable    Currency amounts are integers. See SQL for all constraints and generated read views.');cv.drawRightString(PW-65,52,str(page));cv.showPage()
            page_index.append({'page':page,'module':m,'tables':subset,'scale':scale})
    cv.save()
    (OUT/'diagram-layout.json').write_text(json.dumps({'width':W,'height':H,'tables':master,'modules':modules,'atlas_pages':page_index},indent=2))
    print(json.dumps({'master_width':W,'master_height':H,'atlas_pages':page,'minimum_atlas_font_pt':min(p['scale'] for p in page_index)*10,'tables':len(master)},indent=2))

if __name__=='__main__':build()
