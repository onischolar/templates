#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let get(k,d: "") = meta.at(k, default:d)
  let at(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ],())
  let names = if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let authors = names.join(", ")
  let kind = get("document_kind",d:"thesis")
  let type = if kind=="dissertation" {"dissertation"}else if kind=="project" {"research project"}else{"thesis"}
  let font = if get("typeface")=="arial" {("Arial",)+latin-sans}else if get("typeface")=="calibri" {("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let size = int(get("text_size",d:"12"))*1pt
  let lead = size*1.3
  let single = size*.15
  let members = if meta.is_blind {()}else{get("committee").split("\n").filter(x=>x!="")}
  let seq(c) = if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c) = c.func()==heading and {let level=c.fields().at("level",default:auto);if level==auto{c.fields().at("depth",default:1)==1}else{level==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let folio= context align(center,counter(page).display("1"))
  set document(title:meta.title,author:names)
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",footer:folio,footer-descent:18pt)
  set text(font:font,size:size,lang:"en",fill:black,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(center,{
      v(2em)
      meta.title
      v(1em)
      [by]
      linebreak()
      names.join(linebreak())
      v(2em)
      [A #type presented to the Faculty of the Department of #get("department")]
      linebreak()
      [Loyola Marymount University]
      linebreak()
      [in partial fulfillment of the Requirements for the Degree]
      linebreak()
      get("degree_name")
      v(1em)
      get("graduation")
    })
  }
  if has(at("body")) or has(at("appendix")) or has(at("abstract")) or has(at("bibliography")) {
    if not meta.is_blind and has(get("copyright_year")) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(center,{
        v(2in)
        upper(meta.title)
        linebreak()
        [COPYRIGHT]
        linebreak()
        get("copyright_year")
        linebreak()
        authors
        if has(get("license")){v(1em);get("license")}
      })
    }
    if members.len()>0 {
      pagebreak(weak:true)
      align(center,{
        set par(first-line-indent:0pt,leading:lead)
        [Thesis Advisor/Committee]
        v(1em)
        for member in members {
          v(2.5em)
          pdf.artifact(line(length:3in,stroke:.5pt))
          linebreak()
          member
        }
      })
    }
    show heading:set text(size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading:set block(width:100%,above:lead+size,below:lead,sticky:true)
    show heading.where(level:1):set align(center)
    show heading.where(level:3):set text(style:"italic")
    set heading(numbering:none)
    let major(n,c,outlined:true) = {
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:outlined,n)
      c
    }
    if not meta.is_blind and has(at("dedication")) {major([Dedication],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")) {major([Acknowledgements],at("acknowledgements"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:if e.level==1 {8pt}else{0pt},below:0pt,sticky:e.level==1,e)
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (kind,caption) in ((table,[List of Tables]),(image,[List of Figures])) {
      context {
        let target=figure.where(kind:kind,outlined:true)
        if query(target).len()>0 {
          major(caption,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("abstract")) {major([Abstract],at("abstract"))}
    pagebreak(weak:true)
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:lead,below:lead)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    at("body")
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      {
        set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[Appendix #context counter(heading).display("A"): #it.body]))
        show heading.where(level:2):set heading(numbering:none)
        if not app.any(is-top){heading(level:1,[Supplementary Material])}
        for node in app{if is-top(node){pagebreak(weak:true)};node}
      }
    }
    if has(at("bibliography")) or has(at("bib_manual")) {
      let name=if get("bibliography_heading")=="works-cited" {[Works Cited]}else if get("bibliography_heading")=="bibliography" {[Bibliography]}else{[References]}
      major(name,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)}
        else if has(at("bib_manual")){at("bib_manual")}
      })
    }
  }
}
