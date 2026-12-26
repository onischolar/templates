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
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
      show heading.where(level:1): it=> block(width:100%,above:0pt,below:lead,sticky:true,if centered {align(center,it.body)} else {it.body})
      heading(level:1,numbering:none,outlined:outlined,title)
    }
    body
  }
  let front-slot(k,title,outlined:true) = if has(at(k)) {front-heading(title,at(k),outlined:outlined)}
  let cover-title = upper(meta.title)
  let folio(n) = context align.with(center)(counter(page).display(n))
  set document(title:if has(meta.title) {meta.title} else {"Untitled thesis"},author:if has(name) {(name,)} else {()})
  show: oni-academic-defaults.with(continued: (page, last) => if page > 0 { [Table #counter(figure.where(kind:table)).display("1") continued] })
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  
  align(center,{
    v(.5in)
    if has(meta.title){text(weight:"bold",cover-title)}
    v(1fr)
    center-lines(([A #doc],[Presented to],[The Graduate College of],[Missouri State University]),leading:lead)
    v(1fr)
    center-lines(([In Partial Fulfillment],[of the Requirements for the Degree],get("degree_name"),get("program")),leading:lead)
    v(1fr)
    if has(name){center-lines(([By],name),leading:lead)}
    v(1fr)
    get("graduation")
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("acknowledgements")) or has(at("dedication")) or has(at("contribution")) or has(at("copyright")) {
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:36pt-sz,header:none)
    if has(get("copyright_year")) or has(at("copyright")){
      if has(at("copyright")) {at("copyright")}
      v(1fr)
      if has(get("copyright_year")) and has(name) {align(center,[Copyright #get("copyright_year") by #name])}
      pagebreak(weak:true)
    }
    if has(abs) {
      front-heading("ABSTRACT",{
        set par(first-line-indent:0pt,leading:single,spacing:single+6pt)
        if has(meta.title){strong(upper(meta.title));parbreak()}
        let info=(get("department"),get("program"),get("degree_name"),get("graduation"),name).filter(has)
        if info.len()>0{info.join(linebreak());parbreak()}
        abs
        if keys.len()>0{parbreak();[KEYWORDS: #keys.join(", ")]}
      },outlined:false)
    }
    if has(get("committee")) or has(get("advisor")) or has(get("dean")){
      front-heading("APPROVAL",{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        if has(meta.title){block(width:100%,align(center,strong(upper(meta.title))))}
        if has(name){align(center,[By #name]);parbreak()}
        let degree=(get("degree_name"),get("program")).filter(has).join(", ")
        center-lines(([A #doc Submitted to the Graduate College],[of Missouri State University],if has(degree){[In Partial Fulfillment of the Requirements for the Degree of #degree]}else{[]},get("graduation")),leading:single)
        v(12pt)
        [Approved:]
        if has(get("advisor")){line-signature(get("advisor"))}
        if has(get("committee")){for member in get("committee").split("\n").filter(has){line-signature(member)}}
        if has(get("dean")){line-signature([#get("dean"), Dean])}
      },outlined:false)
    }
    if has(at("acknowledgements")) or has(at("dedication")){
      front-heading("ACKNOWLEDGEMENTS",{
        if has(at("acknowledgements")){at("acknowledgements")}
        if has(at("dedication")){parbreak();at("dedication")}
      },outlined:false)
    }
    if has(at("contribution")){front-heading("AUTHOR CONTRIBUTIONS",at("contribution"),outlined:false)}
    front-heading("TABLE OF CONTENTS",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,"LIST OF TABLES"),(image,"LIST OF FIGURES")) {
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>=1 {
          front-heading(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:36pt-sz,header:none)
    counter(page).update(1)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[#counter(heading).display("1") #upper(it.body)]))
    show heading.where(level:2):set text(weight:"bold")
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
    set figure.caption(separator:[. ])
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:lead,spacing:lead)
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
    if has(at("bibliography")) {
      front-heading(get("references_title",d:"References"),{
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
  }
}
