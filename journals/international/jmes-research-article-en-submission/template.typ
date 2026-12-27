#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif, latin-sans, mono-stack
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let filled(s)=s not in ("",none,[])
  let blind=get("is_blind")==true
  let names=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if filled(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let rows(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.name))
  let institutions=names.map(rows).flatten()
  let units=institutions.map(u=>u.name).dedup()
  let addr(n)={
    let x=institutions.find(u=>u.name==n and filled(u.at("name_en",default:"")))
    if x==none {n} else {x.name_en}
  }
  let is-corr(a)=a.at("corresponding",default:false)==true
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),x=>x.text+str(sym.zws)))
  set page(paper:"a4",margin:20mm,header:none,footer-descent:5pt,footer:context align(right,text(size:9pt,counter(page).display("1"))))
  set document(title:meta.title,author:names.map(nm))
  set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:1.55pt,spacing:7.55pt)
  let para(body,size:10pt)={set text(size:size,top-edge:size,bottom-edge:0pt);body}
  let heading-block(body,level:1)=block(width:100%,above:6pt,below:6pt,sticky:true,{
    set par(justify:false)
    let t=if level==1 {11pt} else {10pt}
    para(if level>=3 {emph(strong(body))} else {strong(body)},size:t)
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let x=numbering(it.numbering,..counter(heading).at(it.location()))
    heading-block([#x#if it.level==1 {[.]} #h(.4em)#it.body],level:it.level)
  }
  let eq=counter(math.equation)
  let fig(k)=counter(figure.where(kind:k))
  let ap=state("jmes-appendix",0)
  let ltr(n)=numbering("A",n)
  let num(n,m)=if n==0 {str(m)} else {ltr(n)+"."+str(m)}
  let e-num(it)="("+num(ap.at(it.location()),eq.at(it.location()).first())+")"
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):it=>context {
    if ap.at(it.location())==0 {it}
    else {block(width:100%,above:4pt,below:4pt,grid(columns:(1fr,auto,1fr),[],align(center,math.equation(block:false,it.body)),align(right,e-num(it))))}
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:it=>context {
    let n=it.counter.get().first()
    let cap=[#strong[#it.supplement #num(ap.get(),n).] #it.body]
    set par(justify:false)
    block(sticky:it.kind == table,width:100%,above:6pt,below:6pt,align(center,para(cap,size:9pt)))
  }
  show ref:it=>context {
    let e=it.element
    if e!=none and ap.at(e.location())>0 and e.func()==math.equation {link(e.location(),e-num(e))}
    else if e!=none and e.func()==figure and ap.at(e.location())>0 {
      let k=e.kind
      let n=fig(k).at(e.location()).first()
      link(e.location(),[#if k==table {[Table]} else {[Figure]} #num(ap.at(e.location()),n)])
    } else {it}
  }
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:4pt)
  show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show raw:set text(font:mono-stack,size:9pt)
  v(16.21pt)
  block(width:112.45pt,height:21pt,below:7.39pt,sticky:true,fill:rgb("#3C6F9A"),
    inset:(left:14.8pt,top:2.2pt),
    scale(x:82%,origin:left,reflow:true,box(text(font:latin-sans,fill:white,hyphenate:false,para(strong[RESEARCH ARTICLE])))))
  block(width:100%,below:7.95pt,sticky:true,para(strong(meta.title),size:14pt))
  let mark-unit=units.len()>1
  if names.len()>0 {
    block(width:100%,below:6.85pt,sticky:true,strong(names.map(a=>{
      let tags=if mark-unit {rows(a).map(u=>u.name).dedup().map(n=>str(units.position(x=>x==n)+1)).join(",")} else {""}
      [#if is-corr(a) {[\*]}#nm(a)#if tags!="" {super(tags)}]
    }).join(", ")))
    for (i,n) in units.enumerate() {
      block(width:100%,below:0.65pt,para([#if mark-unit {super(str(i+1))} #addr(n)],size:9pt))
    }
    let cs=names.filter(is-corr)
    if cs.len()>0 {
      let f(k,t)=if filled(get(k)) { [#t #get(k)] } else {[]}
      let info=cs.map(a=>[#nm(a)#if filled(a.at("email",default:"")) {[, #mail(a.email)]}]).join("; ")
      let orcid=get("correspondence_orcid")
      block(width:100%,above:3pt,below:0.65pt,para([*Corresponding author:* #info #f("correspondence_address",[–]) #f("correspondence_phone",[Phone:]) #if filled(orcid) { [ORCID: #orcid] }],size:9pt))
    }
  }
  else if not blind {
    let f(k,t)=if filled(get(k)) { [#t #get(k)] } else {[]}
    let orcid=get("correspondence_orcid")
    if filled(get("correspondence_address")) or filled(get("correspondence_phone")) or filled(orcid) {
      block(width:100%,above:3pt,below:0.65pt,para([*Corresponding author:* #f("correspondence_address",[]) #f("correspondence_phone",[Phone:]) #if filled(orcid) { [ORCID: #orcid] }],size:9pt))
    }
  }
  let kw=meta.at("keywords_list",default:())
  if "abstract" in slots or kw.len()>0 {
    block(width:100%,above:12pt,below:6pt,grid(columns:(347.05pt,13.55pt,1fr),align:top,
      block(width:100%,inset:5.4pt,fill:rgb("#C4D4E1"),para([#if "abstract" in slots {[*ABSTRACT* – #slots.abstract]}],size:9pt)),
      [],
      block(width:100%,inset:5.4pt,para({
        if kw.len()>0 {
          strong[KEYWORDS]
          for k in kw {linebreak();emph(k)}
        }
      },size:9pt))))
  }
  {
    set par(first-line-indent:(amount:19.85pt,all:true))
    slots.body
  }
  for (k,h) in (("acknowledgements",[Acknowledgements]),("funding_statement",[Funding]),("conflict_statement",[Declaration of Competing Interests]),("contribution",[CRediT Authorship Contribution Statement]),("data_statement",[Data Availability Statement]),("ethics_statement",[Ethics Declaration]),("ai_statement",[Generative AI Disclosure])) {
    if k=="acknowledgements" and not blind and k in slots {heading-block(h,level:2);slots.at(k)}
    else if k!="acknowledgements" and filled(get(k)) and not blind {heading-block(h,level:2);get(k)}
  }
  if "bib_entries" in slots and (slots.bibliography not in (none,[])) {
    heading-block([References],level:2)
    render-bib(slots.at("bib_manual", default: none), leading: 1.55pt, entry-spacing: 1.55pt, hanging-indent: 1.65em);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:1.65em,leading:1.55pt,entry-spacing:1.55pt)}
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let start(it)={ap.update(n=>n+1); eq.update(0);fig(image).update(0);fig(table).update(0);context heading-block([Appendix #ltr(ap.get()) #if it!=none {[: #it]}])}
    show heading.where(level:1):it=>start(it.body)
    context {
      if query(selector(heading.where(level:1)).after(here())).len()==0 {start(none)}
    }
    slots.appendix
  }
  if filled(get("table_legends")) {pagebreak(weak:true);heading-block([Table Legends],level:2);get("table_legends")}
}
