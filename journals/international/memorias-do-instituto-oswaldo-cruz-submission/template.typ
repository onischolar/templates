#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
    let keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
  let abstract-present=keys.any(k=>has(s(k)))
  let main-keys=("introduction","methods","results","discussion","conclusions","body","figures","tables")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:12pt,weight:"regular",style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,strong(meta.title))}
  let pair(label,v)=if has(v) {block(width:100%,above:6pt,[*#label* #v])}
  let field(label,v)=if has(v) {heading(label);v;parbreak()}
  let private(k,label)=if named {field(label,s(k))}
  let safe(k,label)=field(label,if named and has(s(k)) {s(k)} else {s("anonymous-"+k)})
  let author-info()={
    for a in authors {
      block(width:100%)[*#a.name*]
      for u in units(a) {block(width:100%,u)}
      if has(a.at("orcid",default:"")) {pair([ORCID:],a.orcid)}
    }
    if has(g("corresponding_author")) {pair([Corresponding author:],g("corresponding_author"))}
  }
  let title-sheet()={
    title()
    pair([Article type:],g("article_type"))
    pair([Short title:],g("running_title"))
    if named {author-info();pair([Address change:],g("address_change"))}
  }
  let abstract-block()={
    if abstract-present {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (k,label) in (("abstract-background",[INTRODUCTION]),("abstract-objective",[OBJECTIVES]),("abstract-methods",[METHODS]),("abstract-results",[RESULTS]),("abstract-conclusions",[CONCLUSIONS])) {
        if has(s(k)) {block(width:100%)[*#label* #s(k)]}
      }
      parbreak()
    }
    if meta.keywords_list.len()>0 {block(width:100%,above:12pt)[*Keywords:* #meta.keywords_list.join("; ")]}
  }
  let body-content()={
    let method-details()={
      safe("ethics",[Ethics])
      safe("data-availability",[Data availability])
      field([AI declaration],s("ai-declaration"))
    }
    let method-done=false
    for (k,hd) in (("introduction",[Introduction]),("methods",[Methodology]),("body",none),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion])) {
      if has(s(k)) {
        let c=s(k)
        if hd!=none and not c.at("children",default:(c,)).any(x=>x.func()==heading and x.depth==1) {heading(hd)}
        if k=="body" and not method-done {
          let els=c.at("children",default:(c,))
          let start=els.position(e=>e.func()==heading and e.depth==1 and lower(repr(e.body)).contains("method"))
          if start!=none {
            let rest=els.slice(start+1)
            let next=rest.position(e=>e.func()==heading and e.depth==1)
            let cut=if next==none {els.len()} else {start+1+next}
            let c=els.slice(0,cut).join()
            c
            method-details()
            let c=els.slice(cut).join()
            c
            method-done=true
          } else {
            c
          }
        } else {
          c
        }
        if k=="methods" {method-details();method-done=true}
      }
    }
    if not method-done {method-details()}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    render-bib(slots.bibliography,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)
  }
  let appendix()={
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context [Appendix #numbering(h.numbering,..counter(heading).at(h.location())). #h.body]
      let a=s("appendix")
      if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading(level:1,[Additional material])}
      a
    }
  }
  let has-supp=has(s("supplementary"))
  let table-with-notes(t)=context {
    let key=here()
    {
      show footnote:n=>context {
        pdf.artifact([#metadata((key:key,location:n.location(),body:n.body))<local-table-note>])
        let notes=query(<local-table-note>).filter(m=>m.value.key==key)
        let i=notes.position(m=>m.value.location==n.location())
        if i!=none {super(numbering("a",i+1))}
      }
      t
    }
    let table-notes=query(<local-table-note>).filter(m=>m.value.key==key)
    for (i,m) in table-notes.enumerate() {
      block(width:100%,above:3pt)[#super(numbering("a",i+1)) #m.value.body]
    }
    if table-notes.len()>0 {counter(footnote).update(n=>n - table-notes.len())}
  }
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none {return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode=="accepted-main" {
      block(above:6pt,below:6pt)[#f.supplement #numbering(f.numbering,n) is included in Export file: #if f.kind==table {[tables-legends]} else {[artwork]}.]
    }
  }
  let record-table(t)={
    pdf.artifact([#metadata(t)<submission-table>])
    if mode=="accepted-main" {block(above:6pt,below:6pt)[This table is included in Export file: tables-legends.]}
  }
  let artwork(kind,content:true)=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind) {
      block(width:100%,above:12pt,below:5pt,sticky:kind==table)[*#item.supplement #numbering(item.numbering,item.n).* #if item.title!=none {item.title}]
      if content {if kind==table {table-with-notes(item.body)} else {item.body}}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
      parbreak()
    }
    if kind==table and content {
      for t in query(<submission-table>) {table-with-notes(t.value);parbreak()}
    }
  }
  let collected()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    for k in main-keys {
      if has(s(k)) {s(k)}
    }
  }
  show footnote.entry:e=>context {
    if not query(<art-suppressed-note>).any(m=>m.value==e.note.location()) and not query(<local-table-note>).any(m=>m.value.location==e.note.location()) {e}
  }
  let standalone-art()={
    set footnote.entry(separator:[])
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-suppressed-note>])}
      collected()
    }
    if mode=="artwork" {artwork(image)}
    else {artwork(table);heading[Figure legends];artwork(image,content:false);field([Additional figure legends],s("figure-legends"))}
  }
  let statements()={
    private("funding",[Funding])
    private("author-contributions",[Author contributions])
    safe("competing-interests",[Competing interests])
  }
  
  if mode=="artwork" or mode=="tables-legends" {standalone-art()}
  else if mode=="supplement" {title();appendix();field([Supplementary material],s("supplementary"))}
  else {
    if named {title-sheet()} else {title()}
    
    abstract-block()
    
    
    {
      show figure.where(kind:image):f=>if mode=="accepted-main" {record-art(f)} else {f}
      show figure.where(kind:table):f=>if mode=="accepted-main" {record-art(f)} else {table-with-notes(f)}
      show table:t=>if mode=="accepted-main" {record-table(t)} else {t}
      body-content()
      if has(s("figures")) {s("figures")}
      if has(s("tables")) {s("tables")}
    }
    private("acknowledgements",[Acknowledgments])
    statements()
    refs-list()
    if mode=="accepted-main" {
      if has(s("figure-legends")) {block[Figure legends are included in Export file: tables-legends.]}
    } else {field([Figure legends],s("figure-legends"))}
    if mode=="accepted-main" and has(s("appendix")) {block[Appendix material can be exported in Export file: supplement.]} else {appendix()}
    if has-supp {
      if mode=="complete" {field([Supplementary material],s("supplementary"))}
      else {block(above:8pt)[Supplementary material is available in Export file: supplement.]}
    }
  }
}
