#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let work=("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual").any(k=>has(at(k)))
  let phd=get("document_kind")=="dissertation"
  let kind=if phd{[Dissertation]}else{[Thesis]}
  let fonts=if get("font_family")=="calibri"{("Calibri",)+latin-sans}else{("Aptos",)+latin-sans}
  set text(font:fonts,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:if get("binding")=="wide"{1.5in}else{1in},right:1in,top:1in,bottom:1in),numbering:none)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  let centered(x)=align(center,block(width:100%,x))
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  centered({
    set par(first-line-indent:0pt,leading:3pt,spacing:10pt)
    v(60pt)
    upper(meta.title)
    v(56pt)
    if has(name){[By];parbreak();name}
    v(48pt)
    [A #kind submitted in Partial Fulfillment of the Requirements for the Degree of]
    parbreak()
    if has(get("degree")){get("degree")}
    if has(get("department")){[ – #get("department")]}
    v(30pt)
    let members=(get("advisor"),)+get("committee").split(";").filter(s=>s!="")
    if members.any(has){
      [Committee Members]
      for n in members{if has(n){parbreak();n}}
    }
    if has(get("defense_date")){parbreak();[Date of Oral Examination and Final Paper: #get("defense_date")]}
    v(1fr)
    [University of Wisconsin- River Falls]
    if has(get("date")){parbreak();get("date")}
    v(18pt)
  })
  if work{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    if has(at("abstract")){front([Abstract],at("abstract"))}
    if has(at("dedication")){front([Dedication],at("dedication"))}
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:2pt,spacing:10pt)
          show outline.entry:set block(above:8pt,below:8pt)
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:10pt);outline(title:none,target:figure.where(kind:k))})
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    set heading(numbering:none,outlined:true)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,[References])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n)],supplement:[Appendix])
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      at("appendix")
    }
  }
}
