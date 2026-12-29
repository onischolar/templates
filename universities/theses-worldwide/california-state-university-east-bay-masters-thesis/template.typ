#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let get(k,d:"") = meta.at(k,default:d)
  let at(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ],())
  let name = if not meta.is_blind and meta.authors.len()>0 {meta.authors.first().name} else { ""}
  let title = upper(meta.title)
  let font-name = get("font_choice",d:"times")
  let sz = if font-name == "geneva" {10pt} else {12pt}
  let family = if font-name=="courier" {("Courier",)+latin-serif}
    else if font-name=="palatino" {("Palatino",)+latin-serif}
    else if font-name=="geneva" {("Geneva",)+latin-sans}
    else if font-name=="helvetica" {("Helvetica",)+latin-sans}
    else {("Times New Roman",)+latin-serif}
  let lead = sz*1.3
  let single = sz*.15
  let step = sz+lead
  let margin-spec = (top:1.25in,bottom:1.25in,left:1.5in,right:1in)
  let members = if meta.is_blind {()} else {get("committee").split("\n").filter(x=>x!="")}
  let seq(c) = if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c) = c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app = if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count = calc.max(1,app.filter(is-top).len())
  let divider() = pdf.artifact(line(length:1.5in,stroke:.6pt))
  let roman() = context align(center,counter(page).display("i"))
  let arabic() = context {
    let start=query(<east-bay-body-start>).first(default:none)
    if start!=none {align(right,numbering("1",here().page()-start.location().page()+1))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults.with(quote-inset: (left:.5in,right:.5in))
  set page(paper:"us-letter",margin:margin-spec,header:none,footer:none)
  set text(font:family,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  align(center,{
    title
    v(1fr)
    divider()
    v(1fr)
    [A University Thesis Presented to the Faculty]
    linebreak()
    [of]
    linebreak()
    [California State University, East Bay]
    v(1fr)
    divider()
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();get("degree_name")}
    v(1fr)
    divider()
    v(1fr)
    [By]
    if has(name){linebreak();name}
    if has(get("graduation")){linebreak();get("graduation")}
  })
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("preface"))
    or (not meta.is_blind and (has(at("acknowledgements"))))
  )
  if full {
    pagebreak(weak:true)
    set page(numbering:"i",footer:roman(),footer-descent:24pt)
    counter(page).update(2)
    let major(n,c,outlined:true) = {
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(get("copyright_year")) and has(name) {
      align(center+horizon,[Copyright © #get("copyright_year") by #name])
      pagebreak(weak:true)
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")) {
      major([Abstract],{
        set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:lead)
        at("abstract")
      })
    }
    pagebreak(weak:true)
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(center,{
        title
        v(1fr)
        [By]
        if has(name){linebreak();name}
        v(1fr)
      })
      grid(columns:(1fr,2in),align:left,
        [Approved:],[Date:],
      )
      let lines = if members.len()==0{("", "", "")}else{members}
      for m in lines {
        v(20pt)
        grid(columns:(1fr,2in),align:left+top,
          {
            set par(first-line-indent:0pt,leading:single,spacing:single)
            pdf.artifact(line(length:2.5in,stroke:.5pt))
            if has(m){linebreak();m}
          },
          pdf.artifact(line(length:2in,stroke:.5pt)),
        )
      }
      v(1fr)
    }
    if not meta.is_blind and has(at("acknowledgements")) {major([Acknowledgments],at("acknowledgements"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[List of Tables]),(image,[List of Figures])) {
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("preface")) {major([Preface],at("preface"))}
    pagebreak(weak:true)
    set page(numbering:"1",header:arabic(),footer:none,header-ascent:24pt)
    counter(page).update(1)
    [#metadata(none) <east-bay-body-start>]
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading:set block(width:100%,above:lead+3*step,below:lead+step,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead+step,sticky:true,align(center,[Chapter #context counter(heading).display("1")#linebreak()#it.body]))
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set align(left)
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    show quote.where(block:true):set block(above:lead,below:lead)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")) {
      for node in seq(at("body")) {
        if is-top(node) {
          pagebreak(weak:true)
          counter(footnote).update(0)
        }
        node
      }
    }
    if has(at("bibliography")) {
      let n=if get("bibliography_heading")=="works-cited"{[Works Cited]}else if get("bibliography_heading")=="bibliography"{[Bibliography]}else{[References]}
      major(n,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      set figure(outlined:false)
      set heading(numbering:if app-count>1{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix#if app-count>1{[ #context counter(heading).display("A")]}
        #linebreak()
        #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
