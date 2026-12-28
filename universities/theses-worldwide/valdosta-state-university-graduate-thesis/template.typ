#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k,d:"") = meta.at(k,default:d)
  let at(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ],())
  let name = if not meta.is_blind and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let doc = if get("document_kind",d:"thesis") == "dissertation" {"Dissertation"} else {"Thesis"}
  let sz = 12pt
  let single = sz*.15
  let lead = sz*1.3
  let seq(c) = if c.has("children") {c.children.map(seq).flatten()} else {(c,)}
  let is-top(c) = c.func()==heading and {let l=c.fields().at("level",default:auto); if l==auto {c.fields().at("depth",default:1)==1} else {l==1}}
  let app = if has(at("appendix")) {seq(at("appendix"))} else {()}
  let center-lines(lines,leading:single) = align(center,{
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    for c in lines.filter(has) {c;parbreak()}
  })
  let line-signature(role) = block(width:3.2in,align(right,{
    v(.40in)
    line(length:100%,stroke:.6pt)
    text(size:10pt,role)
  }))
  let abs = if has(at("abstract")) and has(at("abstract-en")) {
    if at("abstract")==at("abstract-en") {at("abstract")} else {at("abstract");parbreak();at("abstract-en")}
  } else if has(at("abstract")) {at("abstract")} else {at("abstract-en")}
  let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
  let front-heading(title,body,outlined:true,centered:true) = {
    pagebreak(weak:true)
    
    {
      show heading:set text(size:sz,weight:"regular")
      show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
      show heading.where(level:1): it=> block(width:100%,above:0pt,below:lead,sticky:true,if centered {align(center,it.body)} else {it.body})
      heading(level:1,numbering:none,outlined:outlined,title)
    }
    body
  }
  let front-slot(k,title,outlined:true) = if has(at(k)) {front-heading(title,at(k),outlined:outlined)}
  let cover-title = upper(meta.title)
  let folio(n) = context align.with(center)(counter(page).display(n))
  set document(title:if has(meta.title) {meta.title} else {"Untitled thesis"},author:if has(name) {(name,)} else {()},keywords:keys)
  let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  
  align(center,{
    strong(meta.title)
    v(1fr)
    center-lines(([A #doc submitted],[to the Graduate School],[Valdosta State University],[in partial fulfillment of requirements],[for the degree of],upper(get("degree_name")),if has(get("program")) {[in #get("program")]} else {[]},if has(get("department")) {[in the #get("department")]} else {[]},if has(get("college")) {[of the #get("college")]} else {[]}),leading:lead)
    v(1fr)
    center-lines((get("graduation"),upper(name),get("previous_degrees")),leading:lead)
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("fair_use")) or has(at("acknowledgements")) or has(at("dedication")) {
    pagebreak(weak:true)
    if has(get("copyright_year")) {align(center+horizon,center-lines(([© Copyright #get("copyright_year") #name],[All Rights Reserved])));pagebreak(weak:true)}
    set par(first-line-indent:0pt,leading:single,spacing:single)
    [This #lower(doc), “#meta.title,” #if has(name) {[by #name]}, is approved by:]
    v(lead)
    let roles=()
    if has(get("advisor")) {roles+=(([#doc Committee Chair],get("advisor")),)}
    if has(get("research_member")) {roles+=(([#doc Research Member],get("research_member")),)}
    for (j,n) in get("committee").split("\n").filter(has).enumerate(){roles+=((if j==0 {[Committee Members]} else {[]},n),)}
    if has(get("dean")) {roles+=(([Associate Provost for Graduate Studies and Research],get("dean")),)}
    if roles.len()>0 {
      grid(columns:(1.5in,1fr),column-gutter:18pt,row-gutter:20pt,align:left+top,..roles.map(((r,n))=>(r,block(width:100%,{v(.25in);line(length:100%,stroke:.6pt);linebreak();n}))).flatten())
    }
    v(.35in)
    if has(get("defense_date")) {[Defense Date: #get("defense_date")]}
    if has(at("fair_use")) {front-heading([FAIR USE],at("fair_use"),outlined:false)}
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:36pt-sz)
    counter(page).update(1)
    if has(abs){front-heading([ABSTRACT],{set par(first-line-indent:0pt,leading:lead,spacing:lead);abs;keyword-note})}
    front-heading([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])) {
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>=3 {
          front-heading(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("acknowledgements")) {front-heading([ACKNOWLEDGMENTS],{set par(leading:single,spacing:single);at("acknowledgements")})}
    if has(at("dedication")) {front-heading([DEDICATION],{set par(leading:single,spacing:single);at("dedication")})}
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:36pt-sz,header:none)
    counter(page).update(1)
    set heading(numbering:n=>[Chapter #numbering("I",n):])
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:1):set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:6):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:6):set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,{v(1in);align(center,strong([Chapter #context counter(heading).display("I"): #it.body]))})
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):it=>[#strong(it.body). #h(.15em)]
    show heading.where(level:5):it=>[#strong(emph(it.body)). #h(.15em)]
    show heading.where(level:6):set text(weight:"regular",style:"italic")
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")) {
      let chunk=()
      for node in seq(at("body")) {
        if is-top(node) {
          if chunk.len()>0 {oni-run-in-headings(chunk.join());chunk=()}
          pagebreak(weak:true)
        }
        chunk.push(node)
      }
      if chunk.len()>0 {oni-run-in-headings(chunk.join())}
    }
    if not has(abs) {keyword-note}
    if has(at("bibliography")) {
      front-heading("REFERENCES",{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      
      if not app.any(is-top) {heading(level:1,[Supplementary Material])}
      for node in app {if is-top(node) {pagebreak(weak:true) };node}
    }
  } else {keyword-note}
}
