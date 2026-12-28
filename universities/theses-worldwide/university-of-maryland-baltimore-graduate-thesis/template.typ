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
  let sz=if get("font")=="courier"{10pt}else{12pt}
  let font=if get("font")=="courier"{("Courier",)+mono-stack}else{("Times New Roman",)+latin-serif}
  let phd=get("document_kind")=="dissertation"
  let kind=if phd{[Dissertation]}else{[Thesis]}
  let work=("body","abstract","dedication","acknowledgements","preface","foreword","appendix","bibliography","bib_manual","vita","copyright","abbreviations","glossary","index").any(k=>has(at(k)))
  set text(font:font,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:sz*1.3,spacing:sz*1.3,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:2*sz,below:sz,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  set page(paper:"us-letter",margin:(left:1.25in,right:1.25in,top:1in,bottom:1in),numbering:none)
  if has(at("vita")){
    set par(first-line-indent:0pt,leading:3pt,spacing:8pt)
    if has(name){[Name: #name];parbreak()}
    if has(get("degree")) or has(get("date")){[Degree and Date to be Conferred: #get("degree") #get("date")];parbreak()}
    if has(get("email")){[Email: #get("email")];parbreak()}
    at("vita")
    pagebreak(weak:true)
  }
  if has(at("abstract")){
    heading(level:1,numbering:none,outlined:false,[Abstract])
    set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
    [Title of #kind: #meta.title]
    if has(name){parbreak();name}
    if has(get("degree")){[, #get("degree")]}
    if has(get("date")){[, #get("date")]}
    if has(get("advisor")){parbreak();[#kind Directed by: #get("advisor")]}
    v(sz)
    at("abstract")
    pagebreak(weak:true)
  }
  {
    align(center,block(width:100%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      v(3in)
      meta.title
      v(55pt)
      if has(name){[by];parbreak();name}
      v(1fr)
      [#kind submitted to the Faculty of the School of Graduate Studies of the]
      parbreak()
      [University of Maryland, Baltimore in partial fulfillment]
      parbreak()
      [of the requirements for the degree of]
      if has(get("degree")){parbreak();get("degree")}
      if has(get("date")){parbreak();get("date")}
      v(.75in)
    }))
  }
  if work{
    pagebreak(weak:true)
    if (has(name) and has(get("copyright_year"))) or has(at("copyright")){
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        v(1fr)
        if has(name) and has(get("copyright_year")){[©Copyright #get("copyright_year") by #name];parbreak();[All rights Reserved]}
        if has(at("copyright")){parbreak();at("copyright")}
        v(2fr)
      }))
      pagebreak(weak:true)
    }
    counter(page).update(3)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    if has(at("preface")){front([Preface],at("preface"))}
    if has(at("foreword")){front([Foreword],at("foreword"))}
    if has(at("dedication")){pagebreak(weak:true);align(center,block(width:100%,at("dedication")))}
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
          show outline.entry.where(level:1):set block(above:sz,below:4pt)
          grid(columns:(1fr,1fr),align:(left,right),[Chapter],[Page])
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:3pt,spacing:sz);outline(title:none,target:figure.where(kind:k))})
        }
      }
    }
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    counter(heading).update(0)
    set heading(numbering:if get("heading_numbers")=="plain"{none}else{"1.1"},outlined:true)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    at("body")
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"1.1")
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #n.],supplement:[Appendix])
      at("appendix")
    }
    if has(at("glossary")){front([Glossary],at("glossary"))}
    if has(at("bibliography")) or has(at("bib_manual")){
      front(if has(get("reference_title")){get("reference_title")}else{[References]},{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:sz/2,entry-spacing:sz)}else{at("bib_manual")}
      })
    }
    if has(at("index")){front([Index],at("index"))}
  }
}
