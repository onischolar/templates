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
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none)
  set text(font:latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  
  align(center,{
    cover-title
    v(lead)
    center-lines(([A #doc],[by],name),leading:lead)
    v(.4in)
    center-lines(([Submitted to the College of Graduate Studies of],[Tarleton State University],[in partial fulfillment of the requirements for the degree of],get("degree_name")))
    v(1fr)
    let info=()
    if has(get("advisor")) {info+=([Chair of Committee,],get("advisor"))}
    for (i,n) in get("committee").split("\n").filter(has).enumerate() {info+=(if i==0 {[Committee Members,]} else {[]},n)}
    if has(get("department_head")) {info+=([Head of Department,],get("department_head"))}
    if has(get("dean")) {info+=([Graduate Dean,],get("dean"))}
    if info.len()>0 {align(left,grid(columns:(auto,1fr),row-gutter:single,column-gutter:12pt,align:left+top,..info))}
    v(1fr)
    center-lines((get("graduation"),if has(get("program")) {[Major Subject: #get("program")]} else {[]},if has(get("copyright_year")) {[Copyright #get("copyright_year") #name]} else {[]}))
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("acknowledgements")) or has(at("symbols")) {
    pagebreak(weak:true)
    front-slot("acknowledgements",[Acknowledgements],outlined:false)
    if has(abs) {front-heading([Abstract],{
      let info=(name,meta.title,get("degree_abbreviation"),get("program"),get("graduation"),if has(get("pages")) {get("pages")+" pp."} else {""}).filter(has)
      if info.len()>0 {info.join(", ");parbreak()}
      abs
      keyword-note
    },outlined:false)}
    front-slot("symbols",[Nomenclature],outlined:false)
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:36pt-sz)
    front-heading([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)

    context {
      if query(figure.where(kind:table)).len()+query(figure.where(kind:image)).len()>0 {
        front-heading([LIST OF GRAPHICS],{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          if query(figure.where(kind:table)).len()>0 {
            [TABLE]
            parbreak()
            outline(title:none,target:figure.where(kind:table))
          }
          if query(figure.where(kind:image)).len()>0 {
            v(lead)
            [FIGURE]
            parbreak()
            outline(title:none,target:figure.where(kind:image))
          }
        })
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:36pt-sz,header:none)
    counter(page).update(1)
    set heading(numbering:"I")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
      strong([CHAPTER #context counter(heading).display("I")])
      parbreak()
      v(lead)
      text(weight:"regular",upper(it.body))
    }))
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular")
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
      for node in seq(at("body")) {
        if is-top(node) {pagebreak(weak:true)}
        node
      }
    }
    if not has(abs) {keyword-note}
    if has(at("bibliography")){
      pagebreak(weak:true)
      {
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:0pt,align(center,it.body))
        align(center+horizon,heading(level:1,numbering:none,upper(get("references_title",d:"References"))))
      }
      pagebreak(weak:true)
      render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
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
