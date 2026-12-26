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
  let cover-title = meta.title
  let folio(n) = context align.with(right)(counter(page).display(n))
  set document(title:if has(meta.title) {meta.title} else {"Untitled thesis"},author:if has(name) {(name,)} else {()})
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let raw-running=if has(get("running_title")) {get("running_title")} else {meta.title}
  let words=raw-running.split(" ")
  let short=""
  for w in words {
    let next=if short=="" {w} else {short+" "+w}
    if next.len()>50 {break}
    short=next
  }
  set page(numbering:"1",header:context grid(columns:(1fr,auto),column-gutter:12pt,align:(left,right),upper(short),counter(page).display("1")),header-ascent:36pt)
  align(center,{
    v(1in)
    strong(cover-title)
    parbreak()
    v(lead)
    center-lines(([A #doc],[Submitted to],[The School of Graduate and Professional Studies],get("program"),[Tennessee State University],[In Partial Fulfillment],[of the Requirements for the Degree],get("degree_name"),name,get("graduation")),leading:lead)
    if keys.len()>0 {v(lead);align(left,[#emph[Keywords:] #keys.join(", ")])}
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("dedication")) or has(at("acknowledgements")) or has(at("symbols")) or has(at("vita")) {
    pagebreak(weak:true)
    if has(get("copyright_year")) {
      align(center+horizon,center-lines(([Copyright],cover-title,get("graduation"),name,[© #get("copyright_year")],[All rights reserved]),leading:lead))
      pagebreak(weak:true)
    }
    [To the Graduate School:]
    parbreak()
    [We are submitting a #lower(doc) #if has(name) {[by #name]} entitled #emph(meta.title). We recommend that it be accepted in partial fulfillment of the requirements for the degree#if has(get("degree_name")) {[, #get("degree_name")]}.]
    v(lead)
    if has(get("advisor")) {align(right,block(width:3in,{set par(first-line-indent:0pt,spacing:single,leading:single);v(.25in);line(length:100%);linebreak();get("advisor");linebreak();[Chairperson]}))}
    for member in get("committee").split("\n").filter(has) {align(right,block(width:3in,{set par(first-line-indent:0pt,spacing:single,leading:single);v(.25in);line(length:100%);linebreak();member;linebreak();[Committee Member]}))}
    if has(get("dean")) {v(lead);[Accepted for the Graduate School:];parbreak();get("dean");linebreak();[Dean of the Graduate School]}
    front-slot("dedication",[Dedication])
    front-slot("acknowledgements",[Acknowledgements])
    if has(abs) {front-heading([Abstract],{set par(first-line-indent:0pt);abs})}
    front-slot("symbols",[List of Abbreviations])
    front-heading("Contents",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,"List of Tables"),(image,"List of Figures")) {
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>=5 {
          front-heading(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set heading(numbering:n=>[Chapter #n:])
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
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong([Chapter #context counter(heading).display("1"): #it.body])))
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
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:it=>block(width:100%,sticky:true,below:4pt,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak();emph(it.body)})
    })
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
    if has(at("bibliography")) {
      front-heading("References",{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      
      if not app.any(is-top) {heading(level:1,[Supplementary Material])}
      for node in app {if is-top(node) {pagebreak(weak:true);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)};node}
    }
    front-slot("vita","VITA")
  }
}
