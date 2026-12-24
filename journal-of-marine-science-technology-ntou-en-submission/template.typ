#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let serif=latin-serif.at(1)
  let teal=rgb("#124E64")
  let letterfill=rgb("#E9F3F5")
  let tablefill=rgb("#D7EBEF")
  let folio=context {
    set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:false,leading:1.4pt,spacing:1.4pt)
    align(center,[Page #counter(page).display("1")])
  }
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"us-letter",margin:(top:57.6pt,bottom:54pt,left:64.8pt,right:64.8pt),
    header:none,footer:folio,footer-descent:12.22%)
  set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:15.6pt,spacing:21.6pt,first-line-indent:21.6pt,justify:false)
  let row(c,s:10.5pt,p:13.9pt)={
    set text(font:serif,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:p - s,spacing:p - s,justify:false)
    c
  }
  let nid(..ns)={
    let v=ns.pos()
    if v.len()==1 {numbering("I.",v.first())}
    else {numbering("1.1.",..v.slice(1))}
  }
  set heading(numbering:nid)
  let hd(c,a:10pt,b:3pt,cnt:false,ital:false)=block(width:100%,above:a,below:b,sticky:true,
    align(if cnt {center}else{left},row(text(fill:teal,weight:"bold",style:if ital {"italic"} else {"normal"},c),s:12pt,p:27.6pt)))
  show heading:it=>context hd([
    #if it.numbering!=none {counter(heading).display(it.numbering);h(.4em)}#it.body
  ],a:if it.level==1 {10pt}else{6pt},cnt:it.level==1,ital:it.level>1)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5.5pt)
  show figure.caption:it=>block(sticky:it.kind==table,row([
    #it.supplement #if it.numbering!=none {it.counter.display(it.numbering)}. #it.body
  ]))
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  set table(stroke:.5pt,inset:(x:4.5pt,y:4pt))
  show table:it=>{
    let fields=it.fields()
    let cells=fields.remove("children")
    let head=cells.at(0,default:none)
    if head==none or head.func()!=table.header {it}
    else {
      let color-head(c)={
        if c.func() in (table.hline,table.vline) {c}
        else if c.func()==table.cell {
          let cf=c.fields()
          let body=cf.remove("body")
          if not cf.keys().contains("fill") {cf.insert("fill",tablefill)}
          table.cell(..cf,text(fill:teal,weight:"bold",body))
        } else {table.cell(fill:tablefill,text(fill:teal,weight:"bold",c))}
      }
      let hf=head.fields()
      let hc=hf.remove("children")
      if hc.all(c=>c.func() in (table.hline,table.vline) or c.func()==table.cell and c.has("fill")) {it}
      else {table(..fields,table.header(..hf,..hc.map(color-head)),..cells.slice(1))}
    }
  }
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let lab(t)=row(text(fill:teal,weight:"bold",t))
  let contact=aa.filter(a=>a.at("corresponding",default:false))
  let roles=(
    "original":"Original Article","review":"Review","short":"Short Communication",
    "perspective":"Perspective","technical":"Technical Note",
  )
  let paper-role=roles.at(g("manuscript_type"),default:none)
  let profile=(
    if paper-role!=none { (lab([Article type]),row(paper-role)) } else {()},
    (lab([Manuscript title]),row(strong(upper(meta.title)),s:12pt,p:14.5pt)),
    if aa.len()==0 {()} else {(
      lab([Authors and affiliations]),
      {
        row(aa.map(a=>{
          let ix=af(a).map(u=>numbering("a",keys.position(k=>k==u.name)+1)).dedup()
          [#name(a)#if ix.len()>0 {super(ix.join(","))}]
        }).join([, ]))
        for (i,k) in keys.enumerate() {v(6pt);row([#super(numbering("a",i+1)) #unit(k)])}
      },
    )},
    if contact.len()==0 {()} else {(
      lab([Corresponding author]),
      {
        for a in contact {
          row([#if has(a.at("title",default:"")) {a.title;h(.33em)}#name(a)])
          if has(a.at("email",default:"")) {v(6pt);row([E-mail: #email(a.email)])}
          if contact.len()==1 and has(g("correspondence_phone")) {v(6pt);row([Tel: #g("correspondence_phone")])}
        }
      },
    )},
  ).flatten()
  align(center,grid(columns:(111.6pt,356.4pt),inset:(x:5.5pt,y:4.5pt),
    fill:(x,y)=>if x==0 {letterfill}else{none},align:(x,y)=>left+horizon,..profile))
  v(16pt)
  if "abstract" in slots {hd([Abstract]);slots.abstract}
  if has(g("keywords_list")) {
    v(5pt);row([#strong[Keywords:] #g("keywords_list").join(", ")],s:11pt,p:14.5pt)
  }
  if "highlights" in slots {
    hd([Highlights])
    row(slots.highlights)
  }
  slots.body
  if not blind and has(g("author_contributions")) {hd([Author contributions]);par(g("author_contributions"))}
  if not blind and has(g("competing_interests")) {hd([Conflict of interest]);par(g("competing_interests"))}
  if not blind and ("acknowledgements" in slots or has(g("funding_statement"))) {
    hd([Acknowledgements])
    if "acknowledgements" in slots {slots.acknowledgements}
    if has(g("funding_statement")) {par(g("funding_statement"))}
  }
  if has(g("supplementary_material")) {hd([Supplementary material]);par(g("supplementary_material"))}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    hd([References])
    {
      set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      ({render-bib((slots.at("bib_manual", default: none)), hanging-indent:14.4pt, leading:3.4pt, entry-spacing:9.4pt);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:14.4pt,leading:3.4pt,entry-spacing:9.4pt)}})
    }
  }
  if "appendix" in slots {slots.appendix}
}
