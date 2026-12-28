#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none, "", [])
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let aff=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(n=>n!="").dedup()
  let fields=(
    ("ethics",[Ethical Considerations],("Ethical Approval and Informed Consent","Informed Consent Without Formal Ethical Approval","Not Applicable")),
    ("conflict",[Conflict of Interest],("No Conflict of Interest","Conflict of Interest Disclosed")),
    ("funding",[Funding],("No External Funding","External Funding","Institutional Funding")),
    ("data_availability",[Data Availability Statement],("Available Upon Request","Publicly Available","Restricted Access","Not Applicable")),
    ("ai_use",[Declaration of Generative AI and AI-Assisted Technologies],("Use of AI-Assisted Technologies","No Use of AI-Assisted Technologies"))
  )
  let row(v,n:11pt,w:"regular",a:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    align(a,text(size:n,weight:w,v))
  })
  let section-title(h)=row(h,n:12pt,w:"bold",above:7pt,below:3.85pt,sticky:true)
  let index(a)=a.affiliation_list.map(x=>x.name).filter(x=>x in aff).dedup().map(x=>str(aff.position(n=>n==x)+1))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm),
    header:context{
      if here().page()==1 {row([Jurnal Guru Dikmen dan Diksus],n:9pt)}
      else{
        let short=g("short_title")
        if authors.len()>0 {row(authors.first().name,n:9pt)}
        if ok(short){row(short,n:9pt)}
      }
    },footer:context{
      if here().page()==1{row([#counter(page).display("1") |],n:10pt)}
      else{row([Jurnal Guru Dikmen Diksus | #counter(page).display("1")],n:10pt,a:right)}
    },
  )
  set par(first-line-indent:(amount:12.5mm,all:true),justify:true,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading: e=>block(width:100%,above:7pt,below:3.87pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:8.7pt)
    set text(size:12pt,weight:"bold")
    if e.level==1 {upper(e.body)}else{e.body}
  })
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.65pt)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set align(left+top)
  show table:set text(size:11pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  row(meta.title,n:14pt,w:"bold",a:center,below:8pt,sticky:true)
  if authors.len()>0{
    row(authors.map(a=>{
      let ns=index(a)
      [#a.name#if aff.len()>1 and ns.len()>0{super(ns.join(","))}#if a.name==g("corresponding_author"){super([\*])}]
    }).join([, ]),n:11pt,w:"bold",a:center,below:5pt,sticky:true)
    for (i,u) in aff.enumerate(){row([#if aff.len()>1{super(str(i+1))} #u],n:10pt,a:center,below:1.8pt,sticky:true)}
  }
  if named {
    if ok(g("correspondence_email")){row([Corresponding author: #g("correspondence_email")],n:10pt,a:center,below:5pt,sticky:true)}
  }
  {
    set text(size:11pt)
    set par(first-line-indent:0pt,justify:true,leading:3.54pt,spacing:3.54pt)
    if ok(s("abstract")){
      row([ABSTRACT],n:11pt,w:"bold",a:center,above:6pt,below:3.54pt,sticky:true)
      s("abstract")
    }
    if meta.keywords_list.len()>0{block(above:3.54pt,below:3.54pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  if ok(s("body")){s("body")}
  if named and ok(s("acknowledgements")){section-title([ACKNOWLEDGEMENTS]);s("acknowledgements")}
  if ok(s("bibliography")) or ok(s("bib_manual")){
    section-title([REFERENCES])
    if ok(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  if named and (authors.len()>0 or fields.any(x=>ok(g(x.first())) or g(x.first()+"_choice") not in ("","unset"))){
    row([Author Statements and Declarations],n:11pt,w:"bold",a:center,above:7pt,below:5pt,sticky:true)
    for (i,(k,label,choices)) in fields.enumerate() {
      row([#str(i+1). #label],n:10pt,w:"bold",above:7pt,below:4pt,sticky:true)
      let chosen=g(k+"_choice")
      block(width:100%,breakable:true,inset:(left:13.95pt),{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        table(columns:(56.45pt,1fr,21.7pt),stroke:.5pt,inset:4pt,align:left+top,
          table.header(table.cell(colspan:3)[Select one applicable statement.]),
          ..choices.enumerate().map(((j,choice))=>{
            let key=("a","b","c","d").at(j)
            ([Option #upper(key)], [#strong(choice)#if chosen==key and ok(g(k)){parbreak();g(k)}], if chosen==key{[✓]}else{[]})
          }).flatten()
        )
      })
    }
  }
  if ok(s("appendix")){s("appendix")}
}
