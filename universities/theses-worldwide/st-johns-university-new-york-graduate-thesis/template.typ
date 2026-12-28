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
  let sz=if get("font")=="times"{11pt}else{10pt}
  let font=if get("font")=="times"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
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
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:2in,bottom:1in),numbering:none)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:.7*sz,spacing:.7*sz)
    upper(meta.title)
    v(1.7*sz)
    [A #if phd{[dissertation]}else{[thesis]} submitted in partial fulfillment]
    parbreak()
    [of the requirements for the degree of]
    if has(get("degree")){v(1.7*sz);upper(get("degree"))}
    if has(get("department")){v(1.7*sz);[to the faculty of the];v(1.7*sz);upper(get("department"))}
    if has(get("college")){v(1.7*sz);if has(get("department")){[of];v(1.7*sz)};upper(get("college"))}
    parbreak()
    [at]
    parbreak()
    [ST. JOHN’S UNIVERSITY]
    parbreak()
    [New York]
    if has(name){parbreak();[by];parbreak();name}
    if has(get("date")) or has(get("approval_date")) or has(name) or has(get("advisor")){
      v(30pt)
      let date-line(t,val)=if has(val){[#t #underline(val)]}else{[]}
      block(width:100%,grid(columns:(1fr,1fr),column-gutter:12pt,align:left,date-line([Date Submitted],get("date")),date-line([Date Approved],get("approval_date"))))
      v(32pt)
      grid(columns:(1fr,1fr),column-gutter:36pt,align:left,
        {if has(name){line(length:100%,stroke:.5pt);name}},
        {if has(get("advisor")){line(length:100%,stroke:.5pt);get("advisor")}})
    }
  }))
  if work{
    pagebreak(weak:true)
    set page(margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
    if (has(name) and has(get("copyright_year"))) or has(at("copyright")){
      v(3.5in)
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,leading:sz/2,spacing:sz/2)
        set text(weight:"bold")
        if has(name) and has(get("copyright_year")){[© Copyright by #name #get("copyright_year")];parbreak();[All Rights Reserved]}
        if has(at("copyright")){parbreak();at("copyright")}
      }))
      pagebreak(weak:true)
    }
    if has(at("abstract")){
      heading(level:1,numbering:none,outlined:false,[ABSTRACT])
      align(center,block(width:100%,upper(meta.title)))
      if has(name){v(sz);align(right,name);v(sz)}
      at("abstract")
      pagebreak(weak:true)
    }
    counter(page).update(2)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    if has(at("dedication")){front([DEDICATION],at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if has(at("preface")){front([PREFACE],at("preface"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3);outline(title:none,target:figure.where(kind:k))})
        }
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    counter(heading).update(0)
    set heading(numbering:if get("heading_numbers")=="numbered"{"1.1"}else{none},outlined:true)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    at("body")
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front(if has(get("reference_title")){get("reference_title")}else{[REFERENCES]},{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:sz/2,entry-spacing:sz)}else{at("bib_manual")}
      })
    }
    if has(at("vita")) or ("bachelor_degree","bachelor_date","other_degrees","other_dates").any(k=>has(get(k))){
      pagebreak(weak:true)
      set page(numbering:none,footer:none)
      heading(level:1,numbering:none,outlined:false,[Vita])
      set par(first-line-indent:0pt,leading:sz/2,spacing:sz/2)
      let rows=(( [Name],name ),([Baccalaureate Degree],get("bachelor_degree")),([Date Graduated],get("bachelor_date")),([Other Degrees and Certificates],get("other_degrees")),([Date Graduated],get("other_dates"))).filter(r=>has(r.at(1)))
      if rows.len()>0{grid(columns:(46%,1fr),column-gutter:20pt,row-gutter:12pt,align:left+top,..rows.flatten())}
      if has(at("vita")){v(12pt);at("vita")}
    }
  }
}
