#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:if g("heading_numbers",d:false){(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())}}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  set enum(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):it=>{
    context block(width:100%,sticky:true,[#"<insert Figure " #it.counter.display(it.numbering) #" about here>"])
    it
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(weight:"regular",style:"normal")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("apq-note").step()
    context{let n=counter("apq-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<apq-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  if named{for a in people{block(width:100%,align(center,a.name))}}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  if named{
    set par(first-line-indent:0pt)
    for u in people.map(a=>a.at("affiliation_list",default:())).flatten().map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup(){block(width:100%,align(right,emph(u)))}
    if has(g("correspondence_address")){block(width:100%,align(right,g("correspondence_address")))}
    let selected=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.filter(a=>has(a.at("email",default:"")))
    let cp=if selected.len()>0{selected}else if fallback.len()>0{(fallback.first(),)}else{()}
    for a in cp{if has(a.at("email",default:"")){block(width:100%,align(right,a.email))}}
  }
  context{
    let entries=query(selector(<apq-note>).before(here()))
    if entries.len()>0 or present("notes") or (named and (present("acknowledgements") or present("funding") or present("author-note") or has(g("ai_disclosure")))){
      heading(numbering:none,[Notes])
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if named{
        if present("acknowledgements"){s("acknowledgements");parbreak()}
        if present("funding"){s("funding");parbreak()}
        if present("author-note"){s("author-note");parbreak()}
        if has(g("ai_disclosure")){[AI disclosure: #g("ai_disclosure")];parbreak()}
      }
      for e in entries{block(width:100%,[#str(e.value.n). #e.value.body])}
      s("notes")
    }
  }
  if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  section("Supplementary material","supplement")
}
