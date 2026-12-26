#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let get(k,d: "")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let authors=names.join(", ")
  let degree=get("document_kind",d:"masters")
  let mfa=degree=="mfa"
  let doctoral=degree=="doctoral"
  let type=if doctoral {"Dissertation"}else{"Thesis"}
  let committee=if meta.is_blind {()}else{get("committee").split("\n").filter(x=>x!="")}
  let roman=if mfa or get("roman_case")!="upper" {"i"}else{"I"}
  let size=12pt
  let lead=15.6pt
  let single=1.8pt
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set document(title:meta.title,author:names)
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:size,lang:"en",fill:black,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(center,{
      v(2em)
      meta.title
      linebreak()
      [A #type by]
      if names.len()>0 {linebreak(); names.join(linebreak())}
      v(size+lead)
      [Chapman University]
      linebreak()
      if mfa or get("campus")!="irvine" {[Orange, CA]}else{[Irvine, CA]}
      if has(get("college")){linebreak();get("college")}
      linebreak()
      [Submitted in partial fulfillment of the requirements for the degree of]
      if has(get("degree_name")) {linebreak();get("degree_name")}
      if has(get("graduation")) {linebreak();get("graduation")}
      if committee.len()>0 {
        v(size+lead)
        [Committee in charge:]
        for member in committee {linebreak();member}
      }
      if has(at("cover-logo")) and not meta.is_blind and (mfa or get("cover_logo",d:"show")=="show") {
        v(1fr)
        {
          show figure:set figure(numbering:none,outlined:false)
          show figure:it=>it.body
          block(width:2.5in,align(center,at("cover-logo")))
        }
      }
    })
  }
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")) or has(at("artist-statement")) {
    pagebreak(weak:true)
    {
      set par(first-line-indent:0pt,leading:lead)
      align(center,{
        [The #lower(type) of #authors is approved.]
        v(2em)
        if committee.len()>0 {
          for member in committee {
            v(2em)
            pdf.artifact(line(length:3.5in,stroke:.5pt))
            linebreak()
            member
          }
        }
        if has(get("defense_date")) {v(1.5em);get("defense_date")}
      })
    }
    pagebreak(weak:true)
    set page(numbering:roman,footer:folio(roman),footer-descent:18pt)
    counter(page).update(3)
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(center,{
        v(2.6in)
        meta.title
        linebreak()
        [Copyright © #if not meta.is_blind {get("copyright_year")}]
        if has(authors){linebreak();[by #authors]}
      })
    }
    show heading:set text(size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+size,below:lead,sticky:true)
    show heading.where(level:1):set align(left)
    show heading.where(level:3):set text(style:"italic")
    set heading(numbering:none)
    let major(n,c,outlined:true) = {
      pagebreak(weak:true)
      {
        show heading:set text(weight:"regular")
        show heading.where(level:1):set align(center)
        show heading:set block(width:100%,above:0pt,below:lead,sticky:true)
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))) {
      major([ACKNOWLEDGMENTS],{
        if has(at("dedication")){at("dedication");parbreak()}
        if has(at("acknowledgements")){at("acknowledgements")}
      })
    }
    if not meta.is_blind and has(at("vita")){major([VITA],at("vita"))}
    if has(at("publications")){major([LIST OF PUBLICATIONS],at("publications"))}
    if has(at("abstract")){
      major([ABSTRACT],{
        align(center,{set par(first-line-indent:0pt,leading:lead);meta.title;linebreak();if has(authors){[by #authors]}})
        at("abstract")
      })
    }
    if not mfa or get("mfa_toc",d:true) {
      major([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt,leading:single,spacing:0pt)
        show outline.entry:e=>block(above:0pt,below:0pt,sticky:e.level==1,{
          if e.level==1 and not mfa{v(12pt)}
          if mfa {v(12pt)}
          e
          if e.level==1 and not mfa{v(6pt)}
        })
        outline(title:none,depth:4,indent:.3in)
      },outlined:false)
    }
    for (kind,caption) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])) {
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
    if has(at("abbreviations")){major([LIST OF ABBREVIATIONS],at("abbreviations"))}
    if has(at("symbols")){major([LIST OF SYMBOLS],at("symbols"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    counter(figure.where(kind:image)).update(0)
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
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,[Appendix #context counter(heading).display("A"): #it.body])
        show heading.where(level:2):set heading(numbering:none)
        if not app.any(is-top){heading(level:1,[Supplementary Material])}
        for node in app{if is-top(node){pagebreak(weak:true)};node}
      }
    }
    if has(at("artist-statement")) {
      major([ARTIST STATEMENT],{
        align(center,{set par(first-line-indent:0pt,leading:lead);meta.title;linebreak();if has(authors){[by #authors]}})
        at("artist-statement")
      })
    }
    if has(at("bibliography")) or has(at("bib_manual")) {
      let name=if mfa or get("bibliography_heading")=="works-cited" {[Works Cited]}else if get("bibliography_heading")=="bibliography" {[Bibliography]}else{[References]}
      let bib= {
        set par(first-line-indent:0pt,leading:if mfa {lead}else{single},spacing:lead)
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:if mfa {lead}else{single},entry-spacing:lead)}
        else if has(at("bib_manual")){at("bib_manual")}
      }
      if mfa {
        heading(level:1,numbering:none,name)
        bib
      } else {
        major(name,bib)
      }
    }
  }
}
