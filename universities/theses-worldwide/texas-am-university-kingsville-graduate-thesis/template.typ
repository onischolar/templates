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
  show: oni-academic-defaults.with(continued: (p,last) => if p>0 {
    context {
      let f=query(figure.where(kind:table).before(here())).last(default:none)
      let n=if f==none {counter(figure.where(kind:table)).display("1")} else {numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
      block(width:100%,inset:(bottom:5pt),align(left,[Table #n#" Continued"]))
    }
  })
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  
  align(center,{
    strong(cover-title)
    v(1fr)
    center-lines(([A #doc],[by],name),leading:lead)
    v(1fr)
    center-lines(([Submitted to the College of Graduate Studies],[Texas A&M University–Kingsville],[in partial fulfillment of the requirements for the degree of],get("degree_name")),leading:lead)
    v(1fr)
    center-lines((get("graduation"),if has(get("program")) {[Major Subject: #get("program")]} else {[]}),leading:lead)
    v(.1in)
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("dedication")) or has(at("acknowledgements")) or has(at("contribution")) or has(at("symbols")) {
    pagebreak(weak:true)
    align(center,{
      strong(cover-title)
      v(lead)
      center-lines(([A #doc],[by],name),leading:single)
    })
    v(lead)
    [Approved as to style and content by:]
    let signatures=()
    if has(get("advisor")) {signatures+=((get("advisor"),"Committee Chair"),)}
    for member in get("committee").split("\n").filter(has) {signatures+=((member,"Committee Member"),)}
    if has(get("graduate_representative")) {signatures+=((get("graduate_representative"),"Graduate Council Representative"),)}
    if has(get("dean")) {signatures+=((get("dean"),"Dean, College of Graduate Studies"),)}
    for (n,r) in signatures {
      block(width:100%,breakable:false,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        v(.25in)
        align(center,{line(length:3in,stroke:.6pt);linebreak();n;linebreak();r})
      })
    }
    v(1fr)
    align(center,get("graduation"))
    pagebreak(weak:true)
    set page(numbering:"i",header:folio("i"),header-ascent:36pt)
    if has(abs) {front-heading([Abstract],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      center-lines((meta.title,if has(get("graduation")) {[(#get("graduation"))]} else {[]},if has(get("advisor")) {[Chair of Advisory Committee: #get("advisor")]} else {[]}),leading:lead)
      abs
      if keys.len()>0 {parbreak();[#emph[Keywords:] #keys.join(", ")]}
    })}
    front-slot("dedication",[Dedication])
    front-slot("acknowledgements",[Acknowledgments])
    front-slot("contribution",[Contributors and Funding Sources])
    front-slot("symbols",[List of Abbreviations])
    front-heading("Table of Contents",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,"List of Tables"),(image,"List of Figures")) {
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
    set page(numbering:"1",header:folio("1"),header-ascent:36pt,footer:none)
    counter(page).update(1)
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
    show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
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
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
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
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      if not app.any(is-top) {heading(level:1,[Supplementary Material])}
      for node in app {if is-top(node) {pagebreak(weak:true) ;counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)};node}
    }
  }
}
